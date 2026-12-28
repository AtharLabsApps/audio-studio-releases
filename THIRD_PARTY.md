# Open-source components

| Component | Licence | Source |
|---|---|---|
| FFmpeg n8.1.3 (audio only, built without GPL or non-free parts) | LGPL 2.1 or later | https://github.com/FFmpeg/FFmpeg/tree/n8.1.3 |
| LAME 3.100 | LGPL | https://lame.sourceforge.io |
| libogg, libvorbis, Opus | BSD | https://xiph.org |
| whisper.cpp | MIT | https://github.com/ggml-org/whisper.cpp |
| Silero VAD | MIT | https://github.com/snakers4/silero-vad |
| DeepFilterNet 0.5.6 | MIT or Apache 2.0 | https://github.com/Rikorose/DeepFilterNet |
| sherpa-onnx | Apache 2.0 | https://github.com/k2-fsa/sherpa-onnx |
| ONNX Runtime | MIT | https://github.com/microsoft/onnxruntime |
| UVR MDX-Net Voc_FT model (optional download) | MIT | https://github.com/TRvlvr/model_repo |
| Readex Pro font | SIL OFL 1.1 | https://github.com/ThomasJockin/readexpro |
| AndroidX, Jetpack Compose, Kotlin | Apache 2.0 | https://developer.android.com |

FFmpeg runs as a separate program inside the app. The exact script used to build it, with the versions and configuration, is [third-party/build_ffmpeg.sh](third-party/build_ffmpeg.sh).
