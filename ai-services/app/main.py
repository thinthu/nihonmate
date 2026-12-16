import os
from pathlib import Path
from typing import Literal, Optional
import httpx
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from app.ml.intent_classifier import INTENT_LABELS, evaluate_models, load_best_model

app = FastAPI(title="NihonMate AI & ML Service", version="0.1.0")

OLLAMA_BASE_URL = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "qwen2.5:7b")
ARTIFACTS_DIR = Path(os.getenv("ML_ARTIFACTS_DIR", "./models/intent_classifier"))


class TranslateRequest(BaseModel):
    text: str
    source_lang: Literal["ja", "en", "my"]
    target_lang: Literal["ja", "en", "my"]


class ChatRequest(BaseModel):
    message: str
    mode: Literal["dictionary", "kaiwa", "survival"] = "dictionary"
    level: str = "N4"
    ui_language: Literal["ja", "en", "my"] = "en"


class IntentRequest(BaseModel):
    text: str
    model_name: str = "tfidf_svm"


@app.get("/health")
def health():
    return {"status": "ok", "ollama_model": OLLAMA_MODEL}


@app.post("/api/ai/translate")
async def translate_text(req: TranslateRequest):
    if req.source_lang == req.target_lang:
        return {
            "source_lang": req.source_lang,
            "target_lang": req.target_lang,
            "translated_text": req.text,
            "engine": "passthrough",
        }
    prompt = (
        f"Translate the following text from {req.source_lang} to {req.target_lang}. "
        f"Return only the translation with no extra commentary:
{req.text}"
    )
    try:
        async with httpx.AsyncClient(timeout=30.0) as client:
            resp = await client.post(
                f"{OLLAMA_BASE_URL}/api/generate",
                json={"model": OLLAMA_MODEL, "prompt": prompt, "stream": False},
            )
            resp.raise_for_status()
            data = resp.json()
            return {
                "source_lang": req.source_lang,
                "target_lang": req.target_lang,
                "translated_text": data.get("response", "").strip(),
                "engine": f"ollama:{OLLAMA_MODEL}",
            }
    except Exception as exc:
        raise HTTPException(status_code=503, detail=f"Translation engine unavailable: {exc}")


@app.post("/api/ai/assistant")
async def assistant_chat(req: ChatRequest):
    system_hint = (
        f"You are NihonMate, a helpful Japanese companion for life and study in Japan. "
        f"Mode={req.mode}, learner_level={req.level}, explanation_lang={req.ui_language}. "
        f"Be accurate, practical, and honest when uncertain."
    )
    try:
        async with httpx.AsyncClient(timeout=45.0) as client:
            resp = await client.post(
                f"{OLLAMA_BASE_URL}/api/generate",
                json={
                    "model": OLLAMA_MODEL,
                    "system": system_hint,
                    "prompt": req.message,
                    "stream": False,
                },
            )
            resp.raise_for_status()
            return {"reply": resp.json().get("response", "").strip(), "model": OLLAMA_MODEL}
    except Exception as exc:
        raise HTTPException(status_code=503, detail=f"Ollama unavailable: {exc}")


@app.post("/api/ml/predict-intent")
def predict_intent(req: IntentRequest):
    model = load_best_model(ARTIFACTS_DIR, req.model_name)
    if model is None:
        raise HTTPException(
            status_code=400,
            detail="Intent model not trained yet. Run `python -m app.ml.train` first.",
        )
    pred = str(model.predict([req.text])[0])
    return {"model_name": req.model_name, "predicted_intent": pred}


@app.post("/api/ml/evaluate")
def run_evaluation():
    sample_texts = [
        "What does 駅 mean?", "辞書で言葉を調べて", "ဒီစကားလုံးရဲ့ အဓိပ္ပာယ်က ဘာလဲ",
        "Translate this to Burmese", "英語に翻訳してください", "အင်္ဂလိပ်လို ဘာသာပြန်ပေးပါ",
        "Find nearest convenience store", "近くのコンビニを探して", "အနီးဆုံး စူပါမားကတ် ရှာပါ",
        "Walk to Tokyo Station", "東京駅までの行き方", "ဘူတာကို လမ်းလျှောက်သွားနည်း",
        "Difference between は and が", "はとがの違いは？", "သဒ္ဒါ ရှင်းပြပါ",
        "Let's practice self introduction", "自己紹介の練習をしましょう", "စကားပြော လေ့ကျင့်မယ်",
        "How to ask for a plastic bag?", "レジ袋はもらえますか？", "အရေးပေါ် အကူအညီ လိုတယ်",
    ]
    sample_labels = [
        "dictionary_lookup", "dictionary_lookup", "dictionary_lookup",
        "translation_request", "translation_request", "translation_request",
        "location_search", "location_search", "location_search",
        "navigation_request", "navigation_request", "navigation_request",
        "grammar_explanation", "grammar_explanation", "grammar_explanation",
        "kaiwa_practice", "kaiwa_practice", "kaiwa_practice",
        "everyday_assistance", "everyday_assistance", "everyday_assistance",
    ]
    metrics = evaluate_models(sample_texts, sample_labels, ARTIFACTS_DIR)
    return {"labels": INTENT_LABELS, "models": metrics}
