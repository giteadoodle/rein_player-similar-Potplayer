import argparse
import os
import sys


MODEL_ALIASES = {
    "large": "large-v3",
}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True)
    parser.add_argument("--output", required=True)
    parser.add_argument("--model", default="tiny")
    parser.add_argument("--language", default="auto")
    parser.add_argument(
        "--backend",
        choices=("cpu", "blas", "vulkan", "cuda"),
        default="cpu",
    )
    args = parser.parse_args()

    model_name = MODEL_ALIASES.get(args.model, args.model)

    try:
        from faster_whisper import WhisperModel
    except ImportError:
        print(
            "Faster-Whisper is not installed. Run: "
            "python3 -m pip install faster-whisper",
            file=sys.stderr,
        )
        return 2

    if args.backend == "vulkan":
        print(
            "Vulkan is not provided by Faster-Whisper/CTranslate2. "
            "Use the whisper.cpp Vulkan runtime.",
            file=sys.stderr,
        )
        return 3

    if args.backend == "cuda":
        try:
            model = WhisperModel(
                model_name,
                device="cuda",
                compute_type="float16",
            )
        except Exception as exc:
            print(f"CUDA initialization failed: {exc}", file=sys.stderr)
            return 4
    else:
        os.environ.setdefault("OMP_NUM_THREADS", str(os.cpu_count() or 4))
        if args.backend == "blas":
            os.environ.setdefault("MKL_NUM_THREADS", str(os.cpu_count() or 4))
        model = WhisperModel(model_name, device="cpu", compute_type="int8")
    language = None if args.language in ("", "auto") else args.language
    segments, _ = model.transcribe(
        args.input,
        language=language,
        vad_filter=True,
    )

    def format_timestamp(seconds: float) -> str:
        milliseconds = int(round(seconds * 1000))
        hours, milliseconds = divmod(milliseconds, 3600000)
        minutes, milliseconds = divmod(milliseconds, 60000)
        secs, milliseconds = divmod(milliseconds, 1000)
        return f"{hours:02}:{minutes:02}:{secs:02},{milliseconds:03}"

    with open(args.output, "w", encoding="utf-8") as output:
        for index, segment in enumerate(segments, start=1):
            text = segment.text.strip()
            if not text:
                continue
            output.write(
                f"{index}\n"
                f"{format_timestamp(segment.start)} --> "
                f"{format_timestamp(segment.end)}\n"
                f"{text}\n\n"
            )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
