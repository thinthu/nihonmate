from pathlib import Path
from typing import Dict, List, Optional
import joblib
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics import accuracy_score, confusion_matrix, precision_recall_fscore_support
from sklearn.model_selection import train_test_split
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline
from sklearn.svm import LinearSVC

INTENT_LABELS: List[str] = [
    "dictionary_lookup",
    "translation_request",
    "location_search",
    "navigation_request",
    "grammar_explanation",
    "kaiwa_practice",
    "everyday_assistance",
]


def build_pipelines() -> Dict[str, Pipeline]:
    vec_args = dict(ngram_range=(1, 2), analyzer="char_wb", max_features=4000)
    return {
        "tfidf_svm": Pipeline([
            ("tfidf", TfidfVectorizer(**vec_args)),
            ("clf", LinearSVC(class_weight="balanced", random_state=42)),
        ]),
        "multinomial_nb": Pipeline([
            ("tfidf", TfidfVectorizer(**vec_args)),
            ("clf", MultinomialNB(alpha=0.5)),
        ]),
        "random_forest": Pipeline([
            ("tfidf", TfidfVectorizer(**vec_args)),
            ("clf", RandomForestClassifier(n_estimators=100, random_state=42, n_jobs=-1)),
        ]),
    }


def evaluate_models(texts: List[str], labels: List[str], artifact_dir: Path) -> Dict[str, dict]:
    artifact_dir.mkdir(parents=True, exist_ok=True)
    X_train, X_test, y_train, y_test = train_test_split(
        texts, labels, test_size=0.25, random_state=42, stratify=labels
    )
    report: Dict[str, dict] = {}
    for name, pipeline in build_pipelines().items():
        pipeline.fit(X_train, y_train)
        preds = pipeline.predict(X_test)
        acc = float(accuracy_score(y_test, preds))
        prec, rec, f1, _ = precision_recall_fscore_support(
            y_test, preds, average="weighted", zero_division=0
        )
        cm = confusion_matrix(y_test, preds, labels=INTENT_LABELS).tolist()
        model_path = artifact_dir / f"{name}.joblib"
        joblib.dump(pipeline, model_path)
        report[name] = {
            "accuracy": round(acc, 4),
            "precision": round(float(prec), 4),
            "recall": round(float(rec), 4),
            "f1_score": round(float(f1), 4),
            "confusion_matrix": cm,
            "artifact_path": str(model_path),
        }
    return report


def load_best_model(artifact_dir: Path, model_name: str = "tfidf_svm") -> Optional[Pipeline]:
    path = artifact_dir / f"{model_name}.joblib"
    if path.exists():
        return joblib.load(path)
    return None
