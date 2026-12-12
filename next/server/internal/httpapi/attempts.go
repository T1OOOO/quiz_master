package httpapi

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"mime"
	"net/http"
	"strings"
	"time"
	"unicode/utf8"

	"quiz_master/next/server/internal/attempts"
)

type AttemptService interface {
	Catalog() attempts.Catalog
	Start(context.Context, string) (attempts.Attempt, error)
	Submit(context.Context, string, string, attempts.AnswerRequest) (attempts.Receipt, error)
	Finish(context.Context, string, string) (attempts.Finish, error)
	Reveals(context.Context, string, string) ([]attempts.Reveal, error)
	GetHistory(context.Context, string, string) (attempts.Finish, error)
	ListHistory(context.Context, string) ([]attempts.Finish, error)
}

func AttemptRoutes(s AttemptService, auth TokenAuthenticator) http.Handler {
	mux := http.NewServeMux()
	registerAttemptRoutes(mux, s, auth)
	return noStoreRevealResponses(mux)
}

func Routes(s AttemptService, auth TokenAuthenticator, create GuestCreator, feedback ...FeedbackConfig) http.Handler {
	mux := http.NewServeMux()
	registerIdentityRoutes(mux, create)
	registerAttemptRoutes(mux, s, auth)
	if len(feedback) == 1 && feedback[0].Store != nil {
		registerReportRoutes(mux, auth, feedback[0])
	}
	return noStoreRevealResponses(mux)
}

func noStoreRevealResponses(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if strings.HasPrefix(r.URL.Path, "/v1/attempts/") && (strings.HasSuffix(r.URL.Path, "/reveals") || strings.Contains(r.URL.Path, "/feedback/")) {
			w.Header().Set("Cache-Control", "no-store")
		}
		next.ServeHTTP(w, r)
	})
}

func registerAttemptRoutes(mux *http.ServeMux, s AttemptService, auth TokenAuthenticator) {
	selected, supportsSelection := s.(interface {
		CatalogFor(string) (attempts.Catalog, error)
		StartQuiz(context.Context, string, string) (attempts.Attempt, error)
	})
	sourceCatalog, supportsSourceCatalog := s.(interface {
		SourceCatalogFor(string) (attempts.Catalog, error)
	})
	difficultySelection, supportsDifficulty := s.(interface {
		CatalogForDifficulty(string, string) (attempts.Catalog, error)
		StartDifficultyQuiz(context.Context, string, string, string) (attempts.Attempt, error)
		StartDifficultyRound(context.Context, string, string, string, int) (attempts.Attempt, error)
	})
	difficultyPractice, supportsDifficultyPractice := s.(interface {
		StartDifficultyPracticeQuiz(context.Context, string, string, string) (attempts.Attempt, error)
		StartDifficultyPracticeRound(context.Context, string, string, string, int) (attempts.Attempt, error)
	})
	mux.HandleFunc("GET /v1/catalog", func(w http.ResponseWriter, r *http.Request) {
		id, difficulty, valid := catalogSelection(r)
		if !valid {
			writeAttemptError(w, attempts.ErrValidation)
			return
		}
		if id == "" {
			if difficulty != "" {
				writeAttemptError(w, attempts.ErrValidation)
				return
			}
			writeAttemptJSON(w, http.StatusOK, s.Catalog())
			return
		}
		if difficulty != "" {
			if !supportsDifficulty {
				writeAttemptError(w, attempts.ErrValidation)
				return
			}
			catalog, err := difficultySelection.CatalogForDifficulty(id, difficulty)
			if err != nil {
				writeAttemptError(w, err)
				return
			}
			writeAttemptJSON(w, http.StatusOK, catalog)
			return
		}
		if !supportsSelection {
			writeAttemptError(w, attempts.ErrValidation)
			return
		}
		catalog, err := selected.CatalogFor(id)
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, catalog)
	})
	mux.HandleFunc("GET /v1/rounds", func(w http.ResponseWriter, r *http.Request) {
		id, difficulty, valid := catalogSelection(r)
		if !valid || id == "" || difficulty != "" || !supportsSelection {
			writeAttemptError(w, attempts.ErrValidation)
			return
		}
		catalog, err := selected.CatalogFor(id)
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, struct {
			QuizID string                   `json:"quiz_id"`
			Rounds []attempts.RoundMetadata `json:"rounds"`
		}{catalog.Quiz.QuizID, catalog.Rounds})
	})
	mux.HandleFunc("GET /v1/source-catalog", func(w http.ResponseWriter, r *http.Request) {
		id, valid := sourceCatalogSelection(r)
		if !valid || !supportsSourceCatalog {
			writeAttemptError(w, attempts.ErrValidation)
			return
		}
		catalog, err := sourceCatalog.SourceCatalogFor(id)
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, catalog)
	})
	protected := func(pattern string, f http.HandlerFunc) { mux.Handle(pattern, Authenticate(auth, RequirePrincipal(f))) }
	protected("POST /v1/attempts", func(w http.ResponseWriter, r *http.Request) {
		var body struct {
			QuizID     string  `json:"quiz_id"`
			Round      *int    `json:"round,omitempty"`
			Mode       string  `json:"mode,omitempty"`
			Difficulty *string `json:"difficulty,omitempty"`
		}
		if err := decodeAttemptJSON(w, r, &body); err != nil {
			writeAttemptError(w, attempts.ErrValidation)
			return
		}
		p, _ := PrincipalFromContext(r.Context())
		var a attempts.Attempt
		var err error
		difficulty := ""
		if body.Difficulty != nil {
			difficulty = *body.Difficulty
		}
		if !validDifficulty(difficulty) || (body.Difficulty != nil && difficulty == "") {
			err = attempts.ErrValidation
		} else if body.Mode != "" {
			if difficulty != "" {
				if !supportsDifficultyPractice || body.Mode != "practice" || body.QuizID == "" {
					err = attempts.ErrValidation
				} else if body.Round == nil {
					a, err = difficultyPractice.StartDifficultyPracticeQuiz(r.Context(), p.ID, body.QuizID, difficulty)
				} else {
					a, err = difficultyPractice.StartDifficultyPracticeRound(r.Context(), p.ID, body.QuizID, difficulty, *body.Round)
				}
			} else {
				if body.Mode != "practice" || body.QuizID == "" {
					err = attempts.ErrValidation
				} else if body.Round == nil {
					practice, ok := s.(interface {
						StartPracticeQuiz(context.Context, string, string) (attempts.Attempt, error)
					})
					if !ok {
						err = attempts.ErrValidation
					} else {
						a, err = practice.StartPracticeQuiz(r.Context(), p.ID, body.QuizID)
					}
				} else {
					practice, ok := s.(interface {
						StartPracticeRound(context.Context, string, string, int) (attempts.Attempt, error)
					})
					if !ok {
						err = attempts.ErrValidation
					} else {
						a, err = practice.StartPracticeRound(r.Context(), p.ID, body.QuizID, *body.Round)
					}
				}
			}
		} else if difficulty != "" {
			if !supportsDifficulty || body.QuizID == "" {
				err = attempts.ErrValidation
			} else if body.Round == nil {
				a, err = difficultySelection.StartDifficultyQuiz(r.Context(), p.ID, body.QuizID, difficulty)
			} else {
				a, err = difficultySelection.StartDifficultyRound(r.Context(), p.ID, body.QuizID, difficulty, *body.Round)
			}
		} else if body.Round != nil {
			rounds, ok := s.(interface {
				StartRound(context.Context, string, string, int) (attempts.Attempt, error)
			})
			if !ok || body.QuizID == "" {
				err = attempts.ErrValidation
			} else {
				a, err = rounds.StartRound(r.Context(), p.ID, body.QuizID, *body.Round)
			}
		} else if body.QuizID == "" {
			a, err = s.Start(r.Context(), p.ID)
		} else if supportsSelection {
			a, err = selected.StartQuiz(r.Context(), p.ID, body.QuizID)
		} else {
			err = attempts.ErrValidation
		}
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		// P04's closed attempt DTO has no timing fields. Expose server timing as
		// response metadata without extending the accepted consumer object.
		w.Header().Set("X-Attempt-Started-At", a.StartedAt.Format(time.RFC3339Nano))
		w.Header().Set("X-Attempt-Deadline-At", a.DeadlineAt.Format(time.RFC3339Nano))
		writeAttemptJSON(w, http.StatusCreated, a)
	})
	protected("POST /v1/attempts/{attempt}/answers", func(w http.ResponseWriter, r *http.Request) {
		var req attempts.AnswerRequest
		if err := decodeAttemptJSON(w, r, &req); err != nil {
			writeAttemptError(w, attempts.ErrValidation)
			return
		}
		p, _ := PrincipalFromContext(r.Context())
		receipt, err := s.Submit(r.Context(), p.ID, r.PathValue("attempt"), req)
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, receipt)
	})
	protected("GET /v1/attempts/{attempt}/feedback/{question}", func(w http.ResponseWriter, r *http.Request) {
		practice, ok := s.(interface {
			Feedback(context.Context, string, string, string) (attempts.Reveal, bool, error)
		})
		if !ok {
			writeAttemptError(w, attempts.ErrForbidden)
			return
		}
		p, _ := PrincipalFromContext(r.Context())
		reveal, correct, err := practice.Feedback(r.Context(), p.ID, r.PathValue("attempt"), r.PathValue("question"))
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, map[string]any{"correct": correct, "reveal": reveal})
	})
	protected("POST /v1/attempts/{attempt}/finish", func(w http.ResponseWriter, r *http.Request) {
		var body struct{}
		if err := decodeAttemptJSON(w, r, &body); err != nil {
			writeAttemptError(w, attempts.ErrValidation)
			return
		}
		p, _ := PrincipalFromContext(r.Context())
		f, err := s.Finish(r.Context(), p.ID, r.PathValue("attempt"))
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, f)
	})
	protected("GET /v1/attempts/{attempt}/reveals", func(w http.ResponseWriter, r *http.Request) {
		p, _ := PrincipalFromContext(r.Context())
		reveals, err := s.Reveals(r.Context(), p.ID, r.PathValue("attempt"))
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, reveals)
	})
	protected("GET /v1/history", func(w http.ResponseWriter, r *http.Request) {
		p, _ := PrincipalFromContext(r.Context())
		history, err := s.ListHistory(r.Context(), p.ID)
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, history)
	})
	protected("GET /v1/history/{attempt}", func(w http.ResponseWriter, r *http.Request) {
		p, _ := PrincipalFromContext(r.Context())
		history, err := s.GetHistory(r.Context(), p.ID, r.PathValue("attempt"))
		if err != nil {
			writeAttemptError(w, err)
			return
		}
		writeAttemptJSON(w, http.StatusOK, history)
	})
}
func catalogSelection(r *http.Request) (string, string, bool) {
	query := r.URL.Query()
	for key, values := range query {
		if (key != "quiz_id" && key != "difficulty") || len(values) != 1 || values[0] == "" {
			return "", "", false
		}
	}
	id, difficulty := query.Get("quiz_id"), query.Get("difficulty")
	return id, difficulty, validDifficulty(difficulty)
}

func sourceCatalogSelection(r *http.Request) (string, bool) {
	query := r.URL.Query()
	if len(query) != 1 {
		return "", false
	}
	values, ok := query["quiz_id"]
	if !ok || len(values) != 1 || values[0] == "" {
		return "", false
	}
	return values[0], true
}
func validDifficulty(difficulty string) bool {
	return difficulty == "" || difficulty == "easy" || difficulty == "medium" || difficulty == "hard" || difficulty == "nightmare"
}
func writeAttemptJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(v)
}
func writeAttemptError(w http.ResponseWriter, err error) {
	code, status, retry := "validation_failed", http.StatusInternalServerError, true
	switch {
	case errors.Is(err, attempts.ErrForbidden):
		code, status, retry = "forbidden", http.StatusNotFound, false
	case errors.Is(err, attempts.ErrValidation):
		status, retry = http.StatusBadRequest, false
	case errors.Is(err, attempts.ErrNoMatch):
		code, status, retry = "no_match", http.StatusUnprocessableEntity, false
	case errors.Is(err, attempts.ErrRevision):
		code, status, retry = "stale_revision", http.StatusConflict, false
	case errors.Is(err, attempts.ErrDeadline):
		code, status, retry = "deadline_exceeded", http.StatusConflict, false
	case errors.Is(err, attempts.ErrConflict):
		code, status, retry = "idempotency_conflict", http.StatusConflict, false
	}
	writeAttemptJSON(w, status, struct {
		Code      string            `json:"code"`
		Message   string            `json:"message"`
		Retryable bool              `json:"retryable"`
		Details   map[string]string `json:"details"`
	}{code, "request could not be completed", retry, map[string]string{}})
}
func decodeAttemptJSON(w http.ResponseWriter, r *http.Request, target any) error {
	media, _, err := mime.ParseMediaType(r.Header.Get("Content-Type"))
	if err != nil || media != "application/json" {
		return attempts.ErrValidation
	}
	raw, err := io.ReadAll(http.MaxBytesReader(w, r.Body, 64<<10))
	if err != nil || !utf8.Valid(raw) {
		return attempts.ErrValidation
	}
	d := json.NewDecoder(bytes.NewReader(raw))
	d.UseNumber()
	if err = checkJSONValue(d, 0); err != nil {
		return err
	}
	if _, err = d.Token(); err != io.EOF {
		return attempts.ErrValidation
	}
	d = json.NewDecoder(bytes.NewReader(raw))
	d.DisallowUnknownFields()
	if err = d.Decode(target); err != nil {
		return attempts.ErrValidation
	}
	return nil
}

// Reject duplicate/case-aliased keys and nulls before decoding. Go's decoder
// otherwise silently accepts these ambiguous inputs, including nested answers.
func checkJSONValue(d *json.Decoder, depth int) error {
	if depth > 16 {
		return attempts.ErrValidation
	}
	token, err := d.Token()
	if err != nil || token == nil {
		return attempts.ErrValidation
	}
	delim, ok := token.(json.Delim)
	if !ok {
		if depth == 0 {
			return attempts.ErrValidation
		}
		return nil
	}
	switch delim {
	case '{':
		seen := map[string]bool{}
		for d.More() {
			key, err := d.Token()
			if err != nil {
				return attempts.ErrValidation
			}
			s, ok := key.(string)
			if !ok || seen[s] || s != strings.ToLower(s) {
				return attempts.ErrValidation
			}
			seen[s] = true
			if err = checkJSONValue(d, depth+1); err != nil {
				return err
			}
		}
		end, err := d.Token()
		if err != nil || end != json.Delim('}') {
			return attempts.ErrValidation
		}
	case '[':
		if depth == 0 {
			return attempts.ErrValidation
		}
		for d.More() {
			if err := checkJSONValue(d, depth+1); err != nil {
				return err
			}
		}
		end, err := d.Token()
		if err != nil || end != json.Delim(']') {
			return attempts.ErrValidation
		}
	default:
		return attempts.ErrValidation
	}
	return nil
}
