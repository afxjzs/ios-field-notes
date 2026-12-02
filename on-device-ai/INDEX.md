# On-device AI: Foundation Models and Vision

**Read this topic if** the app uses Foundation Models (Apple's on-device LLM, iOS 26+), Vision OCR
(`VNRecognizeTextRequest`), Vision animal detection, or image feature prints. **Skip it if** there's
no on-device ML.

From three apps in 2026 (iOS 26, iPhone 15 Pro and 16 Pro): receipt OCR plus LLM name cleanup
(Flutter with Swift platform channels), poster OCR plus LLM structuring with feature-print matching,
and recipe-to-graph structuring. The lessons are framework-level and apply to pure Swift.

| If you see / need | Read |
|---|---|
| A small prompt edit made output much worse; model outputs your prompt's example text | [prompts-and-guided-generation.md](prompts-and-guided-generation.md) |
| Using `@Generable` / `@Guide`; model confuses list indexes | [prompts-and-guided-generation.md](prompts-and-guided-generation.md) |
| Checking availability; what to do when the model isn't there | [availability-and-fallback.md](availability-and-fallback.md) |
| Simulator reports the model `.available`, then generation throws | [availability-and-fallback.md](availability-and-fallback.md) |
| Model drops items, returns different counts run to run, is slow | [model-limits.md](model-limits.md) |
| Repairing model output with deterministic rules; when to replace the LLM | [model-limits.md](model-limits.md) |
| Vision OCR config; prices split in two; columns interleaved; confidence is always ~1.0 | [vision-ocr.md](vision-ocr.md) |
| OCR returns nothing useful for a sideways photo; geometry-based filtering drops everything | [vision-ocr.md](vision-ocr.md) |
| "Could not create inference context" on the simulator; storing feature prints | [vision-on-simulator-and-feature-prints.md](vision-on-simulator-and-feature-prints.md) |
| Designing the pipeline: latency, safety nets, human review, PII, beta flags, learning from corrections | [pipeline-design.md](pipeline-design.md) |
| Debugging a non-deterministic pipeline on device; building an eval set | [instrument-and-evaluate.md](instrument-and-evaluate.md) |
