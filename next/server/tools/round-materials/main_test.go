package main

import (
	"encoding/json"
	"os"
	"strings"
	"testing"
)

func TestPublishedStudyCoverage(t *testing.T) {
	const assets = "../../../apps/quiz_app/assets/"
	var catalog []struct {
		ID    string `json:"quiz_id"`
		Count int    `json:"questions_count"`
	}
	var study output
	for path, dst := range map[string]any{"catalog.json": &catalog, "study/round-materials.json": &study} {
		data, err := os.ReadFile(assets + path)
		if err != nil {
			t.Fatal(err)
		}
		if err := json.Unmarshal(data, dst); err != nil {
			t.Fatal(err)
		}
	}
	if len(catalog) == 0 || study.SchemaVersion != schema {
		t.Fatal("missing catalog or unexpected reader schema")
	}
	counts := map[string]int{}
	next := map[string]int{}
	for _, r := range study.Rounds {
		if r.Round != next[r.QuizID] || len(r.Materials) == 0 {
			t.Fatalf("invalid round %s/%d", r.QuizID, r.Round)
		}
		next[r.QuizID]++
		for _, m := range r.Materials {
			if !strings.Contains(m.Explanation, "\nОтвет: ") || publicExplanation(m.Explanation) != m.Explanation {
				t.Fatalf("invalid explanation %s/%d", r.QuizID, r.Round)
			}
		}
		counts[r.QuizID] += len(r.Materials)
	}
	for _, p := range catalog {
		if counts[p.ID] != p.Count {
			t.Errorf("%s has %d reader cards for %d questions", p.ID, counts[p.ID], p.Count)
		}
	}
}

func TestCheckAnswersPreservesEditorialProseButRejectsDrift(t *testing.T) {
	reader := func(s string) output {
		return output{SchemaVersion: schema, Rounds: []roundMaterial{{QuizID: "test", Materials: []material{{Explanation: s}}}}}
	}
	source := reader("Автор?\nОтвет: Ван Гог\nКороткая заметка.")
	if err := checkAnswers(source, reader("Автор?\nОтвет: Ван Гог\nПодробный разбор.")); err != nil {
		t.Fatal(err)
	}
	for _, bad := range []string{"Автор?\nОтвет: Дали", "Автор?\nОтвет: Ван Гог или Дали", "Год?\nОтвет: Ван Гог"} {
		if checkAnswers(source, reader(bad)) == nil {
			t.Errorf("accepted mismatch %q", bad)
		}
	}
}
