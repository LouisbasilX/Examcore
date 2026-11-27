# Software Requirements Specification (SRS) - ExamCore

## 1. Introduction
ExamCore is a fast, 100% offline Windows desktop application built in C# .NET.

## 2. Functional Requirements (FR)
- **FR-1 (Role Selection):** The system shall allow users to select their role.
- **FR-2 (Student Onboarding):** Students shall enter their Name and Phone Number.
- **FR-3 (Teacher Authentication):** Teachers must log in with a username and password.
- **FR-4 (Question Bank):** Teachers can view, search, add, and delete questions.
- **FR-5 (Test Creation):** Teachers can group specific questions into a Test.
- **FR-6 (Teacher Dashboard):** The dashboard shall display recent student attempts.
- **FR-7 (Take Timed Quiz):** Students can take assigned tests. A countdown timer shall be displayed.
- **FR-8 (Auto-Grade & Submit):** The system shall auto-submit when the timer reaches 0:00.
- **FR-9 (Review Mode):** Correct answers highlighted in green and incorrect in red.
- **FR-10 (Student History):** Students can view past results.
- **FR-11 (Teacher Settings):** Manage accounts and set File Lock Password.
- **FR-12 (Student Settings):** Update Name and Phone Number.

## 3. Non-Functional Requirements (NFR)
- **NFR-1 (Usability):** Distraction-free, dark theme.
- **NFR-2 (Performance):** Grading calculations under 100ms.
- **NFR-3 (Reliability):** 100% offline reliability.
- **NFR-4 (Security):** AES encryption on JSON data files.
- **NFR-5 (Data Validation):** Forms must validate inputs.