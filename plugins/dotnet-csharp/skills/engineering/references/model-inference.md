# Machine-learning models in .NET applications

Applies only when the repository already uses machine learning or the user requests model integration. Do not add Hugging Face, ONNX Runtime, ML.NET, Python, GPU dependencies, or model downloads to an unrelated project.

## Choose the integration

First decide what is needed: remote inference, local inference, training, or conversion. Prefer the repository's existing inference stack or provider. If there is none, compare a hosted API with local inference before adding packages or downloading large artifacts.

Options: a Hugging Face hosted inference service or endpoint; a model hosted in the application's environment; an ONNX model run with ONNX Runtime or an existing .NET ML stack; a provider the project already uses.

Compare on privacy, latency, availability, deployment, licensing, and cost.

## Models from Hugging Face

- Read the model card: intended task, architecture, tokenizer and preprocessing, formats, license, access conditions, known limitations.
- Confirm the license permits the intended commercial, internal, or redistributed use. Gating and usage restrictions are requirements; never bypass access controls.
- Pin a specific revision or immutable artifact where practical, and verify downloaded files against published hashes. Record model id, revision, conversion steps, and configuration.
- Treat model files and custom model code as untrusted input. Execute or load custom code only after its source is reviewed and the user authorizes that trust.
- Keep tokens and credentials in the project's secret management, with the narrowest scope. Never put them in source, logs, errors, or build output. Gated models need authentication and sometimes prior approval.
- Send private data, prompts, documents, or user content to an external service only when the product design and the user's authorization allow it.

## Compatibility and correctness

- Check together: model format, opset, input and output tensors, tokenizer, preprocessing, postprocessing, runtime package, execution provider, OS, architecture, hardware.
- For ONNX Runtime, confirm the exact C# package and execution provider for the target platform, including native dependencies, driver compatibility, deployment size, and a CPU or other supported fallback.
- A model that loads is not necessarily correct. Validate representative inputs, output shape and meaning, task quality, numerical tolerance, and failure behavior against a baseline.

## Performance and resources

Follow [performance.md](performance.md), and in addition:

- Measure end to end: tokenization, preprocessing, data transfer, execution, postprocessing. Compare local and remote under representative load.
- Measure peak and steady memory, model load time, CPU/GPU use, batching delay, and concurrency where relevant.
- Bound request size, generated output, batch size, and execution time. Define behavior for overload, cancellation, timeout, missing accelerator, and service failure.
- Try quantization, batching, a smaller model, GPU acceleration, or session and buffer reuse only after checking quality, compatibility, limits, and measured benefit.
- Dispose native resources as documented. Share a heavyweight session only if the runtime and the application's concurrency model support it.
- Do not claim GPU, quantization, or local inference is faster, cheaper, or more private without evidence from the target environment.
