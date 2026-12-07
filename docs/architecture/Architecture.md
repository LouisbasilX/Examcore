# System Architecture & Data Flow

ExamCore strictly adheres to an **N-Tier Layered Architecture**.

## 1. Presentation Layer (UI & Screens)
- **Location:** `src/ExamCore/Screens/` and `src/ExamCore/Core/QuizForm.cs`
- **Responsibility:** Renders the dark-themed UI, handles events, displays data.

## 2. Business Logic Layer (Core Engine)
- **Location:** `src/ExamCore/Core/`
- **Components:** `ExamClock` (timer logic), `GradingService` (score comparison), `ExamSession`.

## 3. Data Access Layer (Storage)
- **Location:** `src/ExamCore/Storage/`
- **Technology:** `System.Text.Json` using the Repository Pattern.

## 4. Security Layer (Encryption)
- **Location:** `src/ExamCore/Storage/Crypto.cs`
- **Technology:** AES-256.

## 5. Data Flow Map
1. **Teacher creates a Test:** `TeacherTestsView` -> `JsonTestRepository` -> `tests.json`
2. **Student takes a Test:** `QuizForm` -> `ExamClock` -> `GradingService` -> `JsonResultRepository` -> `results.json`
3. **Dashboard loads:** `TeacherDashboardView` -> `JsonResultRepository.LoadAll()`