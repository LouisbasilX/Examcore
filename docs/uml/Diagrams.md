# System UML Diagrams

## 1. Use Case Diagram
```mermaid
flowchart LR
    Teacher([Teacher])
    Student([Student])
    Teacher --> ManageBank(Manage Question Bank)
    Teacher --> CreateTests(Create/Manage Tests)
    Teacher --> ViewRoster(View Student Roster)
    Student --> RegProfile(Register Name & Phone)
    Student --> TakeExam(Take Timed Exam)
    TakeExam --> AutoGrade(Auto-Grade)
    TakeExam -.> AutoSubmit(Auto-Submit on Timeout)
```

## 2. Class Diagram
```mermaid
classDiagram
    class Question {
        +int Id
        +string Topic
        +string Text
        +List~string~ Options
        +int CorrectIndex
    }
    class TestModel {
        +int Id
        +string Name
        +int DurationMinutes
        +List~int~ QuestionIds
    }
    class ExamResult {
        +string TestName
        +string StudentName
        +int Score
        +int Total
    }
    GradingService ..> ExamResult : Produces
    ExamClock ..> ExamResult : Provides Time
```

## 3. Sequence Diagram
```mermaid
sequenceDiagram
    participant S as Student
    participant UI as StudentTestsView
    participant QF as QuizForm
    participant EC as ExamClock
    participant GS as GradingService
    S->>UI: Click Start Test
    UI->>QF: new QuizForm()
    QF->>EC: Start Timer
    S->>QF: Submit Test
    QF->>EC: Stop Timer
    QF->>GS: Grade()
    GS-->>QF: Return ExamResult
    QF->>S: Display Review
```

## 4. Activity Diagram
```mermaid
stateDiagram-v2
    [*] --> RoleSelection
    RoleSelection --> TeacherLogin : Teacher
    RoleSelection --> StudentOnboarding : Student
    TeacherLogin --> TeacherDashboard
    StudentOnboarding --> StudentDashboard
    StudentDashboard --> ActiveExam
    ActiveExam --> CalculateScore
    CalculateScore --> SaveResultsToJSON
    SaveResultsToJSON --> ReviewMode
    ReviewMode --> [*]
```