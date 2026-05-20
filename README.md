# AuraCam
Empowering elderly and visually impaired creators to capture perfect, blur-free photos through on-device AI and real-time spatial audio guidance.  By pairing a zero-shutter rolling buffer with AAA accessibility, AuraCam automatically tracks smiles, open eyes, and sharp focus—giving everyone an autonomous path into content creation.

# AuraCam 📸✨

> **Empowering elderly and visually impaired creators to capture and share mathematically perfect, blur-free moments through on-device AI and real-time spatial audio guidance.**

AuraCam completely reimagines the mobile camera experience. Instead of forcing users to rely on technical dexterity or sight to hit a shutter button, AuraCam utilizes a rolling frame buffer and on-device machine learning to automatically capture high-end, perfectly composed, smile-optimized photos and videos. 

By marrying **Elderly-First Simplicity** with **AAA-Standard Accessibility**, AuraCam bridges the digital divide—giving ignored demographics an autonomous runway into the modern creator economy.

---

## 🚀 Key Features

### 1. The Smart Capture Pipeline (On-Device AI)
* **Zero-Shutter-Lag Rolling Buffer:** Continually analyzes a 30-FPS memory stream to isolate the single most stable, vibrant millisecond.
* **Biometric Expression Scoring:** Real-time extraction of facial landmarks ensuring `smileConfidence > 0.85` and `eyesOpenProbability > 0.90` before auto-triggering.
* **Dynamic Sharpness Evaluation:** Filters out motion blur using hardware-accelerated Laplacian variance calculations.
* **Auto-Horizon Stabilization:** Cross-references internal device gyroscopes to automatically level composition.

### 2. Inclusive Guidance Engine (Spatial Haptics & Audio)
* **Semantic Frame Descriptions:** Converts visual scenes into directional text-to-speech insights (e.g., *"One person detected, center frame, moving closer. Hold steady..."*).
* **Haptic Positioning System:** Emits continuous rhythmic haptic pulses when the primary subject is perfectly centered.
* **Universal Accessibility:** Built from the ground up to support aggressive Dynamic Type scaling (up to 300%) and complete native screen reader integration (VoiceOver / TalkBack).

### 3. High-Contrast, Zero-Friction UX
* **Biometric-Only Onboarding:** A streamlined, 2-step permission and mode selection interface (Standard High-Contrast Mode vs. Full Voice-Guided Mode).
* **Gesture-Driven Interface:** Entire viewfinder acts as a tap target; swipe horizontally to toggle photo/video, double-tap to read out the current frame composition.
* **The Smart Share Sheet:** A simplified 4-button overlay linking directly to WhatsApp deep-links, social stories (TikTok/Instagram), a dedicated Family Cloud, and deletion with an omnipresent undo banner.

---

## 🛠️ Tech Stack & Architecture

AuraCam is built strictly as a **fully native application** to avoid the translation latency introduced by cross-platform frameworks, ensuring real-time camera manipulation and rock-solid screen-reader reliability.

### iOS Client
* **UI Framework:** SwiftUI + Combine
* **Camera Subsystem:** AVFoundation (`CMSampleBuffer` pipeline)
* **Machine Learning & Core Sensors:** CoreML + Vision Framework, ARKit (spatial depth tracking)
* **Accessibility:** Native Accessibility APIs + `AVSpeechSynthesizer`

### Android Client *(In Development)*
* **UI Framework:** Jetpack Compose
* **Camera Subsystem:** CameraX / Camera2 API (`ImageAnalysis` pipeline)
* **Machine Learning:** ML Kit Face & Object Detection + Google Code Scanner
* **Accessibility:** TalkBack optimization + Android `Vibrator` & `TextToSpeech` engines

---

## 📦 Project Structure

```text
auracam-mobile/
├── iOS/                     # Native iOS SwiftUI Application
│   ├── Sources/
│   │   ├── CameraPipeline/  # AVFoundation & CoreML logic
│   │   ├── GuidanceEngine/  # TTS and Haptics systems
│   │   ├── UI/              # Accessible views & high-contrast design
│   │   └── Sharing/         # System share extensions & deep-linking
│   └── Tests/
└── Android/                 # Native Android Jetpack Compose Application (Coming Soon)
