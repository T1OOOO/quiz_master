// round-materials derives reader-only study cards from canonical published
// packs. It must never serialize options, question IDs, revisions, or private
// grading: the client needs only an exact round coordinate and explanations.
package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"

	"quiz_master/next/server/internal/attempts"
	"quiz_master/next/server/internal/content"
)

const schema = "qm-round-materials/v1"

type material struct {
	Explanation string `json:"explanation"`
}

type roundMaterial struct {
	QuizID      string     `json:"quiz_id"`
	Round       int        `json:"round"`
	Title       string     `json:"title_ru"`
	Description string     `json:"description_ru,omitempty"`
	Materials   []material `json:"materials"`
}

type output struct {
	SchemaVersion string          `json:"schema_version"`
	Rounds        []roundMaterial `json:"rounds"`
}

func fail(err error) {
	if err != nil {
		panic(err)
	}
}

// publicExplanation removes editorial answer-comparison prose retained in a
// legacy source explanation. The remaining fact is safe to publish before a
// player sees the question options.
func publicExplanation(value string) string {
	value = strings.TrimSpace(value)
	for _, marker := range []string{"Другие варианты:", "Other options:", " — это термин, обозначающий иррациональный", " — это правильный ответ"} {
		if i := strings.Index(value, marker); i >= 0 {
			value = strings.TrimSpace(value[:i])
		}
	}
	return value
}

func main() {
	repo := flag.String("repo", ".", "repository root")
	outputPath := flag.String("output", "next/apps/quiz_app/assets/study/round-materials.json", "public reader asset")
	quiz := flag.String("quiz", "", "optional canonical quiz id")
	apply := flag.Bool("apply", false, "write the generated asset")
	check := flag.Bool("check-answers", false, "compare published question/answer pairs without overwriting editorial articles")
	flag.Parse()
	if *check && (*apply || *quiz != "") {
		fail(fmt.Errorf("--check-answers requires the full catalog and cannot be combined with --apply"))
	}

	repoRoot, err := filepath.Abs(*repo)
	fail(err)
	contentRoot := filepath.Join(repoRoot, "next", "content")
	entries, err := os.ReadDir(contentRoot)
	fail(err)
	generated := output{SchemaVersion: schema}
	for _, entry := range entries {
		if !entry.IsDir() || (*quiz != "" && entry.Name() != *quiz) {
			continue
		}
		appendQuiz(&generated, filepath.Join(contentRoot, entry.Name()))
	}
	// Some deployed packs are imported directly from legacy sources. Only
	// include matching catalog identities and counts, never superseded aliases.
	var packs []struct {
		ID    string `json:"quiz_id"`
		Count int    `json:"questions_count"`
	}
	catalog, err := os.ReadFile(filepath.Join(repoRoot, "next/apps/quiz_app/assets/catalog.json"))
	fail(err)
	fail(json.Unmarshal(catalog, &packs))
	wanted := map[string]int{}
	for _, pack := range packs {
		if pack.Count >= 40 && (*quiz == "" || pack.ID == *quiz) {
			wanted[pack.ID] = pack.Count
		}
	}
	taxonomy, err := content.LoadTaxonomy(filepath.Join(repoRoot, "metadata", "tags.v1.json"))
	fail(err)
	fail(filepath.WalkDir(filepath.Join(repoRoot, "quizzes"), func(path string, entry os.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if entry.IsDir() || filepath.Ext(path) != ".json" {
			return nil
		}
		draft, manifest, err := content.ImportWithTaxonomy(path, taxonomy)
		if err != nil || wanted[draft.QuizID] == 0 || wanted[draft.QuizID] != len(draft.Questions) {
			return nil
		}
		var bundle content.Bundle
		bundle.Quiz.QuizID = draft.QuizID
		bundle.PrivateGrading = make(map[string]content.Grading)
		for _, q := range draft.Questions {
			bundle.Quiz.Questions = append(bundle.Quiz.Questions, content.PublicQuestion{QuestionID: q.QuestionID, Stem: q.Stem, Options: q.Options})
			bundle.PrivateGrading[q.QuestionID] = q.Grading
		}
		// Production imports these files directly. A historical bundle can
		// have the same ID but fewer questions or different ordering.
		kept := generated.Rounds[:0]
		for _, round := range generated.Rounds {
			if round.QuizID != draft.QuizID {
				kept = append(kept, round)
			}
		}
		generated.Rounds = kept
		appendRounds(&generated, bundle, manifest)
		delete(wanted, draft.QuizID)
		return nil
	}))
	sort.Slice(generated.Rounds, func(i, j int) bool {
		if generated.Rounds[i].QuizID == generated.Rounds[j].QuizID {
			return generated.Rounds[i].Round < generated.Rounds[j].Round
		}
		return generated.Rounds[i].QuizID < generated.Rounds[j].QuizID
	})
	if *check {
		path := *outputPath
		if !filepath.IsAbs(path) {
			path = filepath.Join(repoRoot, path)
		}
		raw, err := os.ReadFile(path)
		fail(err)
		var published output
		fail(json.Unmarshal(raw, &published))
		fail(checkAnswers(generated, published))
		fmt.Printf("Checked question and answer order in %d rounds\n", len(generated.Rounds))
		return
	}
	if !*apply {
		fmt.Printf("ready: %d exact public round materials\n", len(generated.Rounds))
		return
	}
	data, err := json.MarshalIndent(generated, "", "  ")
	fail(err)
	data = append(data, '\n')
	path := *outputPath
	if !filepath.IsAbs(path) {
		path = filepath.Join(repoRoot, path)
	}
	fail(os.MkdirAll(filepath.Dir(path), 0o755))
	fail(os.WriteFile(path, data, 0o644))
	fmt.Printf("generated: %d exact public round materials -> %s\n", len(generated.Rounds), path)
}

func appendQuiz(generated *output, directory string) {
	manifestData, err := os.ReadFile(filepath.Join(directory, "manifest.json"))
	fail(err)
	var manifest content.Manifest
	fail(json.Unmarshal(manifestData, &manifest))
	bundleData, err := os.ReadFile(filepath.Join(directory, "bundle.json"))
	fail(err)
	var bundle content.Bundle
	fail(json.Unmarshal(bundleData, &bundle))
	if bundle.Quiz.QuizID == "" || bundle.Quiz.QuizID != manifest.CanonicalQuizID {
		panic("invalid canonical quiz identity: " + directory)
	}
	appendRounds(generated, bundle, manifest)
}
func appendRounds(generated *output, bundle content.Bundle, manifest content.Manifest) {
	explanations := make(map[string]string, len(manifest.Questions))
	for _, question := range manifest.Questions {
		explanations[question.CanonicalID] = publicExplanation(question.Explanation)
	}
	for index := 0; index < attempts.QuestionRoundCount(len(bundle.Quiz.Questions)); index++ {
		questions, err := attempts.QuestionRound(bundle.Quiz.Questions, index)
		fail(err)
		materials := make([]material, 0, len(questions))
		for _, question := range questions {
			explanation := explanations[question.QuestionID]
			if explanation == "" {
				materials = nil
				break
			}
			answer := canonicalAnswer(bundle, question)
			text := question.Stem + "\n"
			if answer != "" {
				text += "Ответ: " + answer + "\n"
			}
			text = strings.ReplaceAll(text+explanation, "**", "")
			materials = append(materials, material{Explanation: text})
		}
		// A partial card would imply coverage where none exists, so publish only
		// complete exact rounds.
		if len(materials) != len(questions) {
			continue
		}
		generated.Rounds = append(generated.Rounds, roundMaterial{
			QuizID:      bundle.Quiz.QuizID,
			Round:       index,
			Title:       manifest.Title,
			Description: manifest.Description,
			Materials:   materials,
		})
	}
}

// canonicalAnswer resolves private grading to public option labels. The
// reader asset receives only the human-readable answer, never option IDs.
func canonicalAnswer(bundle content.Bundle, question content.PublicQuestion) string {
	grading, ok := bundle.PrivateGrading[question.QuestionID]
	if !ok {
		return ""
	}
	ids := grading.CorrectOptionIDs
	if grading.CorrectOptionID != "" {
		ids = []string{grading.CorrectOptionID}
	}
	if len(ids) == 0 {
		if len(grading.AcceptedVariants) > 0 {
			return grading.AcceptedVariants[0]
		}
		return ""
	}
	labels := make([]string, 0, len(ids))
	for _, id := range ids {
		for _, option := range question.Options {
			if option.OptionID == id {
				labels = append(labels, option.Text)
				break
			}
		}
	}
	return strings.Join(labels, ", ")
}

// The prose after the answer may have been expanded independently. Compare
// the exact prompt and answer at each coordinate used by the practice UI.
func checkAnswers(expected, published output) error {
	if published.SchemaVersion != schema || len(expected.Rounds) == 0 || len(published.Rounds) != len(expected.Rounds) {
		return fmt.Errorf("unexpected reader schema or round count")
	}
	for i, want := range expected.Rounds {
		got := published.Rounds[i]
		if want.QuizID != got.QuizID || want.Round != got.Round || len(want.Materials) != len(got.Materials) {
			return fmt.Errorf("quiz %s round %d: unexpected coordinate or question count", want.QuizID, want.Round)
		}
		for j, question := range want.Materials {
			prefix, rest, ok := strings.Cut(question.Explanation, "\nОтвет: ")
			answer, _, _ := strings.Cut(rest, "\n")
			key := prefix + "\nОтвет: " + answer
			actual := got.Materials[j].Explanation
			if !ok || answer == "" || (actual != key && !strings.HasPrefix(actual, key+"\n")) {
				return fmt.Errorf("quiz %s round %d question %d: prompt or answer differs from practice", want.QuizID, want.Round, j+1)
			}
		}
	}
	return nil
}
