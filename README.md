# OmniStream

OmniStream is a production-ready iOS application that enables simultaneous dual-camera live streaming and recording. Users can customize the visual layout of front and back camera feeds via a drag-and-drop interface, and the final composited video is broadcasted or saved exactly as designed.

## Features
- **Multi-Cam Capture**: Utilizes `AVCaptureMultiCamSession` for iOS 13+ devices (iPhone XS and newer). Gracefully falls back to single-camera on older devices.
- **Custom Layout Editor**: SwiftUI-based canvas with drag, pinch, and rotate gestures. Layouts are persisted using `@AppStorage`.
- **GPU-Accelerated Compositing**: Uses Core Image backed by Metal to composite raw `CVPixelBuffer`s in real-time, ensuring 60 FPS performance.
- **Local Recording**: Saves the final composited MP4 directly to the user's Photo Library via `AVAssetWriter`.
- **RTMP Streaming**: Integrates HaishinKit to broadcast the composited video and synchronized audio to any RTMP server (Twitch, YouTube, etc.).

## Prerequisites
- **Xcode**: 14.0 or later
- **iOS Deployment Target**: 13.0 or later
- **Hardware**: iPhone XS or newer for Multi-Cam support. (Older devices will use single-camera fallback).

## Setup Instructions

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/yourusername/OmniStream.git
   cd OmniStream
