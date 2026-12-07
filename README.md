# 🎓 ExamCore

**ExamCore** is a fast, secure, 100% offline Windows desktop application built in C# .NET. It is designed to eliminate grading bottlenecks by delivering timed, auto-graded exams without requiring an internet connection.

> **📍 IMPORTANT: Branch Information** 
> The primary master branch for this project is **`feature/onuamah-core`**. 
> This branch contains the final, fully integrated, and working application from all three team members. **Please clone this branch to run the project.**

---

## ✨ Key Features

### 👨‍🏫 For Teachers
*   **Secure Login:** Protect administrative features with password authentication.
*   **Question Bank:** Create, view, search, and delete multiple-choice questions categorized by Topic.
*   **Test Creation:** Group questions into custom exams and set strict time limits.
*   **Live Dashboard:** Monitor recent student attempts and track overall class performance.
*   **File Lock Encryption:** Set a master password to AES-encrypt the local JSON database, preventing students from cheating by editing the files.

### 🧑‍🎓 For Students
*   **Quick Onboarding:** Enter your name and phone number, which is remembered for future sessions.
*   **Distraction-Free Exam Player:** A clean, dark-themed UI with a prominent countdown timer.
*   **Auto-Submit:** The test enforces a strict time limit and auto-submits exactly at 0:00.
*   **Instant Review:** Correct answers are highlighted in green, and incorrect choices in red immediately after submission.
*   **Result History:** Review past attempts and scores at any time.

---

## 🛠️ Technology Stack
*   **Framework:** C# .NET 11 (Windows Forms)
*   **UI Design:** 100% Code-Only, Dark Mode, Custom Card Layouts.
*   **Data Storage:** System.Text.Json (Local offline storage)
*   **Security:** AES-256 Symmetric Encryption
*   **Testing:** xUnit

---

## 🚀 Getting Started

### Prerequisites
*   .NET 11 SDK (or higher)
*   Windows OS (required for Windows Forms)

### Installation & Run
1. Clone the specific master branch:
   git clone -b feature/onuamah-core https://github.com/LouisbasilX/Examcore.git
2. Navigate to the root folder:
   cd Examcore
3. Build and run the application:
   dotnet run --project src/ExamCore

---

## 👥 The Team (Group 11)
This project was developed using Agile (Scrum) methodology over two 1-week sprints.

*   **Onuamah Uzochukwu** - Lead C# Dev & QA (Core Engine, Testing, Integration)
*   **Oluchukwu Nwufo** - PM, Requirements & UI (Screens, SRS, Test Logs)
*   **Chidilibemma Aroh** - Modeller & Architect (Storage, Encryption, UML)
