# 👁️ Retinal-AI: Automated Retinal Disease Diagnosis System

> **A Dual-Branch Deep Learning Solution for Early Detection of Retinal Conditions using Optical Coherence Tomography (OCT) Scans.**

---

## 📋 Abstract
Retinal-AI is a cross-platform mobile application designed to assist ophthalmologists and patients in screening for retinal diseases. The system integrates a **Dual-Branch Fusion Model** combining **Convolutional Neural Networks (ResNet18)** for local feature extraction and **Vision Transformers (ViT)** for global context analysis. The platform offers real-time diagnosis, a secure patient portal, a clinician dashboard, and an AI-powered conversational assistant.

## 🚀 Key Features

### 👨‍⚕️ For Clinicians
* **Dr. Dashboard:** View a real-time queue of patient uploads.
* **Review System:** Analyze AI predictions vs. actual scans.
* **Patient Management:** Access patient history and previous diagnoses.

### 👤 For Patients
* **Easy Upload:** Direct upload of OCT scans from the mobile gallery.
* **Real-Time Analysis:** Get diagnostic results (CNV, DME, Drusen, Normal) in seconds.
* **Scan History:** Securely store and retrieve past records.
* **AI Vision Assistant:** Chat with a Gemini-powered bot about symptoms and eye health.

### 🧠 The AI Core
* **Architecture:** Hybrid CNN-Transformer Fusion.
* **Backbone:** ResNet18 (Texture/Edges) + Custom ViT (Structural Relationships).
* **Explainability:** Grad-CAM integration for visual heatmap generation.

---

## 🛠️ Tech Stack

| Component | Technology |
| :--- | :--- |
| **Frontend** | Flutter (Dart), Provider, Google Fonts |
| **Backend** | Supabase (PostgreSQL, Auth, Storage, Edge Functions) |
| **AI Engine** | Python, PyTorch, Torchvision, PIL |
| **Chatbot** | Google Gemini 1.5 Flash API |
| **Architecture** | Microservices (Decoupled Frontend & Inference Engine) |

---

## ⚙️ Installation & Setup

### Prerequisites
* Flutter SDK (3.0+)
* Python (3.9+)
* Supabase Account

### 1. Database Setup (Supabase)
1.  Create a new Supabase Project.
2.  Run the SQL scripts provided in `sql/schema.sql` (or the Table Editor) to create:
    * `profiles` table (Role-based access).
    * `scans` table (Medical records).
    * `oct-scans` storage bucket.
3.  Disable RLS or set up Policies for 'Authenticated' access.

### 2. Backend (AI Service)
Navigate to the backend folder and install dependencies:
```bash
cd retinal_ai_backend
pip install torch torchvision requests pillow supabase
```

Configure your API Keys in `main.py`:
```python
SUPABASE_URL = "https://your-project.supabase.co"
SUPABASE_KEY = "your-service-role-key"
```

Start the Inference Worker:
```bash
python main.py
```

### 3. Mobile App (Flutter)
Navigate to the app root:
```bash
cd retinal_ai_app
flutter pub get
```

Configure keys in `lib/main.dart`:
```dart
await Supabase.initialize(
  url: 'https://your-project.supabase.co',
  anonKey: 'your-anon-key',
);
```

Run the app:
```bash
flutter run
```

---

## �� Usage Guide

### Test Credentials
* **Patient Login:** `patient@test.com` / `password123`
* **Doctor Login:** `doctor@test.com` / `password123`

### Workflow
1.  **Login** as a Patient.
2.  Navigate to **"New Diagnosis"**.
3.  Upload an OCT image.
4.  Wait for the **"Processing..."** status.
5.  Receive result: **"DME (Diabetic Macular Edema) - 98.5%"**.
6.  Click the **Chat Button** to ask the AI Assistant about the result.

---

## 👥 Project Team
Submitted by:
* **Tarun Sharma** (22IT551)
* **Abhishek Sharma** (22IT552)
* **Kushagra Ameta** (22IT488)
* **Seabata Enoch Lebabo** (22IT440)

**Guide:** Prof. Prachi K. Shah
**Department:** Information Technology, BVM Engineering College

---

## ⚠️ Medical Disclaimer
This system is a prototype developed for academic research purposes only. It is **not** FDA-approved and should not be used as a substitute for professional medical diagnosis or treatment.
