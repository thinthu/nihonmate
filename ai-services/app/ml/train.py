import os
from pathlib import Path
from app.main import run_evaluation

if __name__ == "__main__":
    results = run_evaluation()
    for model_name, metrics in results["models"].items():
        print(model_name, metrics)
