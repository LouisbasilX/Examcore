@echo off
title Chidilibemma - ExamCore Auto-Push
chcp 65001 >nul
SETLOCAL EnableDelayedExpansion

echo ==================================================
echo 🚀 RUNNING CHIDILIBEMMA'S AUTO-PUSH SCRIPT
echo ==================================================
echo.

echo [1/6] Checking Git Repository...
git rev-parse --is-inside-work-tree >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Not inside a Git repository! Cloning the project...
    if exist "ExamCore" rmdir /s /q "ExamCore"
    git clone https://github.com/YOUR-USERNAME/ExamCore.git ExamCore
    if %ERRORLEVEL% neq 0 (
        echo [ERROR] Failed to clone repository. Make sure Git is installed and you have internet.
        pause
        exit /b 1
    )
    cd ExamCore
    echo [OK] Repository cloned.
) else (
    echo [OK] Already inside a Git repository.
)
echo.

echo [2/6] Checking Branches...
git checkout main
git pull origin main >nul 2>&1
git checkout feature/chidilibemma-storage >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo Creating new branch...
    git checkout -b feature/chidilibemma-storage
)
git pull origin feature/chidilibemma-storage >nul 2>&1
echo [OK] Branch ready.
echo.

echo [3/6] Creating Folders...
if not exist "src\ExamCore\Storage" mkdir "src\ExamCore\Storage"
if not exist "src\ExamCore\Data" mkdir "src\ExamCore\Data"
if not exist "docs\uml" mkdir "docs\uml"
if not exist "docs\architecture" mkdir "docs\architecture"
echo [OK] Folders created.
echo.

echo [4/6] Writing Exact Local Code Files (Storage & Data)...
echo Writing src\ExamCore\Storage\Crypto.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;

namespace ExamCore.Storage;

public static class Crypto
{
    public static string Encrypt(string plainText, string password)
    {
        if (string.IsNullOrEmpty(password)) return plainText;
        using var aes = Aes.Create();
        aes.Key = SHA256.HashData(Encoding.UTF8.GetBytes(password));
        aes.IV = new byte[16];
        using var encryptor = aes.CreateEncryptor(aes.Key, aes.IV);
        using var ms = new MemoryStream();
        using (var cs = new CryptoStream(ms, encryptor, CryptoStreamMode.Write))
        using (var sw = new StreamWriter(cs)) sw.Write(plainText);
        return Convert.ToBase64String(ms.ToArray());
    }

    public static string Decrypt(string cipherText, string password)
    {
        if (string.IsNullOrEmpty(password)) return cipherText;
        try
        {
            using var aes = Aes.Create();
            aes.Key = SHA256.HashData(Encoding.UTF8.GetBytes(password));
            aes.IV = new byte[16];
            using var decryptor = aes.CreateDecryptor(aes.Key, aes.IV);
            using var ms = new MemoryStream(Convert.FromBase64String(cipherText));
            using var cs = new CryptoStream(ms, decryptor, CryptoStreamMode.Read);
            using var sr = new StreamReader(cs);
            return sr.ReadToEnd();
        }
        catch { return string.Empty; }
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Storage\Crypto.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Storage\Crypto.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Storage\JsonRepositories.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.Json;
using ExamCore.Contracts;

namespace ExamCore.Storage;

public class SettingsRepository : ISettingsRepository
{
    private readonly string _dir = Path.Combine(AppContext.BaseDirectory, "Data");
    private readonly string _path;
    private readonly string _tPath;
    private static readonly JsonSerializerOptions _options = new() { PropertyNameCaseInsensitive = true, WriteIndented = true };

    public SettingsRepository()
    {
        Directory.CreateDirectory(_dir);
        _path = Path.Combine(_dir, "settings.json");
        _tPath = Path.Combine(_dir, "teachers.json");
    }

    public AppSettings Load()
    {
        if (!File.Exists(_path)) return new AppSettings(false, "");
        try { return JsonSerializer.Deserialize<AppSettings>(File.ReadAllText(_path), _options) ?? new AppSettings(false, ""); }
        catch { return new AppSettings(false, ""); }
    }

    public void Save(AppSettings settings) => File.WriteAllText(_path, JsonSerializer.Serialize(settings, _options));

    public IReadOnlyList<TeacherAccount> LoadTeachers()
    {
        if (!File.Exists(_tPath)) return new List<TeacherAccount> { new("teacher", "examcore") };
        try { return JsonSerializer.Deserialize<List<TeacherAccount>>(File.ReadAllText(_tPath), _options) ?? new List<TeacherAccount>(); }
        catch { return new List<TeacherAccount>(); }
    }

    public void SaveTeachers(IReadOnlyList<TeacherAccount> teachers) => File.WriteAllText(_tPath, JsonSerializer.Serialize(teachers, _options));
}

public class JsonQuestionRepository : IQuestionRepository
{
    private readonly string _path = Path.Combine(AppContext.BaseDirectory, "Data", "questions.json");
    private readonly ISettingsRepository _settings;
    private static readonly JsonSerializerOptions _options = new() { PropertyNameCaseInsensitive = true, WriteIndented = true };

    public JsonQuestionRepository(ISettingsRepository settings) => _settings = settings;

    public IReadOnlyList<Question> LoadQuestions()
    {
        if (!File.Exists(_path)) return new List<Question>();
        var pwd = _settings.Load().FileLockPassword;
        var raw = File.ReadAllText(_path);
        
        // FALLBACK LOGIC: Try to decrypt, if it fails, use raw
        var json = Crypto.Decrypt(raw, pwd);
        if (string.IsNullOrWhiteSpace(json)) json = raw;
        if (string.IsNullOrWhiteSpace(json)) return new List<Question>();
        
        try { return JsonSerializer.Deserialize<List<Question>>(json, _options)?.Where(q => q != null).ToList() ?? new List<Question>(); } 
        catch { return new List<Question>(); }
    }

    public void SaveQuestions(IReadOnlyList<Question> questions)
    {
        var pwd = _settings.Load().FileLockPassword;
        var json = JsonSerializer.Serialize(questions, _options);
        File.WriteAllText(_path, Crypto.Encrypt(json, pwd));
    }
}

public class JsonTestRepository : ITestRepository
{
    private readonly string _path = Path.Combine(AppContext.BaseDirectory, "Data", "tests.json");
    private readonly ISettingsRepository _settings;
    private static readonly JsonSerializerOptions _options = new() { PropertyNameCaseInsensitive = true, WriteIndented = true };

    public JsonTestRepository(ISettingsRepository settings) => _settings = settings;

    public IReadOnlyList<TestModel> LoadTests()
    {
        if (!File.Exists(_path)) return new List<TestModel>();
        var pwd = _settings.Load().FileLockPassword;
        var raw = File.ReadAllText(_path);
        
        // FALLBACK LOGIC
        var json = Crypto.Decrypt(raw, pwd);
        if (string.IsNullOrWhiteSpace(json)) json = raw;
        if (string.IsNullOrWhiteSpace(json)) return new List<TestModel>();
        
        try { return JsonSerializer.Deserialize<List<TestModel>>(json, _options) ?? new List<TestModel>(); } 
        catch { return new List<TestModel>(); }
    }

    public void SaveTests(IReadOnlyList<TestModel> tests)
    {
        var pwd = _settings.Load().FileLockPassword;
        var json = JsonSerializer.Serialize(tests, _options);
        File.WriteAllText(_path, Crypto.Encrypt(json, pwd));
    }
}

public class JsonResultRepository : IResultRepository
{
    private readonly string _path = Path.Combine(AppContext.BaseDirectory, "Data", "results.json");
    private readonly ISettingsRepository _settings;
    private static readonly JsonSerializerOptions _options = new() { PropertyNameCaseInsensitive = true, WriteIndented = true };

    public JsonResultRepository(ISettingsRepository settings) => _settings = settings;
    
    public void Save(ExamResult result)
    {
        var all = LoadAll().ToList();
        all.Add(result);
        
        var pwd = _settings.Load().FileLockPassword;
        var json = JsonSerializer.Serialize(all, _options);
        File.WriteAllText(_path, Crypto.Encrypt(json, pwd));
    }

    public IReadOnlyList<ExamResult> LoadAll()
    {
        if (!File.Exists(_path)) return new List<ExamResult>();
        
        var pwd = _settings.Load().FileLockPassword;
        var raw = File.ReadAllText(_path);
        
        // FALLBACK LOGIC
        var json = Crypto.Decrypt(raw, pwd);
        if (string.IsNullOrWhiteSpace(json)) json = raw;

        try { return JsonSerializer.Deserialize<List<ExamResult>>(json, _options) ?? new List<ExamResult>(); } 
        catch { return new List<ExamResult>(); }
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Storage\JsonRepositories.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Storage\JsonRepositories.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Data\questions.json...
powershell -NoProfile -Command "$text = @'"
[
  { "id": 1, "topic": "Math - Taylor/Maclaurin", "text": "What is the Maclaurin series expansion for e^x?", "options": ["1 + x + x^2/2! + x^3/3! + ...", "x - x^3/3! + x^5/5! - ...", "1 - x^2/2! + x^4/4! - ...", "x + x^2/2 + x^3/3 + ..."], "correctIndex": 0 },
  { "id": 2, "topic": "Math - Taylor/Maclaurin", "text": "What is the Maclaurin series for sin(x)?", "options": ["1 + x + x^2/2! + ...", "x - x^3/3! + x^5/5! - ...", "1 - x^2/2! + x^4/4! - ...", "x + x^3/3! + x^5/5! + ..."], "correctIndex": 1 },
  { "id": 3, "topic": "Math - Taylor/Maclaurin", "text": "What is the Maclaurin series for cos(x)?", "options": ["1 + x + x^2/2! + ...", "x - x^3/3! + x^5/5! - ...", "1 - x^2/2! + x^4/4! - ...", "1 + x^2/2! + x^4/4! + ..."], "correctIndex": 2 },
  { "id": 4, "topic": "Math - Taylor/Maclaurin", "text": "The Taylor series is centered at which point for a Maclaurin series?", "options": ["x = 1", "x = a", "x = 0", "x = infinity"], "correctIndex": 2 },
  { "id": 5, "topic": "Math - Taylor/Maclaurin", "text": "What is the general formula for the Taylor series of f(x) centered at a?", "options": ["Sum f^n(a)/n! * (x-a)^n", "Sum f^n(0)/n! * x^n", "Sum f(a)/n! * (x-a)^n", "Sum f^n(a) * (x-a)^n"], "correctIndex": 0 },
  { "id": 6, "topic": "Math - Taylor/Maclaurin", "text": "What is the Maclaurin series for 1/(1-x)?", "options": ["1 + x + x^2 + x^3 + ...", "1 - x + x^2 - x^3 + ...", "x + x^2 + x^3 + ...", "1 + x/1! + x^2/2! + ..."], "correctIndex": 0 },
  { "id": 7, "topic": "Math - Taylor/Maclaurin", "text": "For what values of x does the Maclaurin series for ln(1+x) converge?", "options": ["|x| < 1", "-1 < x <= 1", "-1 <= x < 1", "All real x"], "correctIndex": 1 },
  { "id": 8, "topic": "Math - Taylor/Maclaurin", "text": "What is the Lagrange error bound formula?", "options": ["R_n(x) = f^(n+1)(c)/(n+1)! * (x-a)^(n+1)", "R_n(x) = f^(n)(c)/n! * (x-a)^n", "R_n(x) = f(a)/n! * (x-a)^n", "R_n(x) = f^(n+1)(a)/(n)! * (x-a)^n"], "correctIndex": 0 },
  { "id": 9, "topic": "Math - Taylor/Maclaurin", "text": "What is the Maclaurin series for e^(-x^2)?", "options": ["1 - x^2 + x^4/2! - x^6/3! + ...", "1 + x^2 + x^4/2! + x^6/3! + ...", "x - x^2/2 + x^3/3 - ...", "1 - x + x^2/2! - x^3/3! + ..."], "correctIndex": 0 },
  { "id": 10, "topic": "Math - Taylor/Maclaurin", "text": "If f(x) = x^3, what is the Taylor series centered at a=1?", "options": ["1 + 3(x-1) + 3(x-1)^2 + (x-1)^3", "1 + (x-1) + (x-1)^2 + (x-1)^3", "x^3", "3 + 3(x-1) + 3(x-1)^2"], "correctIndex": 0 },
  { "id": 11, "topic": "Math - Multivariate", "text": "What does Fubini's Theorem state?", "options": ["Order of integration can be swapped for continuous functions", "Partial derivatives commute", "A function is continuous if its partials exist", "The gradient is perpendicular to level curves"], "correctIndex": 0 },
  { "id": 12, "topic": "Math - Multivariate", "text": "Which condition is required to apply Fubini's Theorem to a double integral?", "options": ["The function must be bounded and continuous almost everywhere", "The function must be differentiable", "The region must be a circle", "The function must be odd"], "correctIndex": 0 },
  { "id": 13, "topic": "Math - Multivariate", "text": "What is Clairaut's Theorem about?", "options": ["Mixed partial derivatives are equal if they are continuous", "Integration by parts", "The divergence theorem", "The chain rule for multivariable functions"], "correctIndex": 0 },
  { "id": 14, "topic": "Math - Multivariate", "text": "What is the Jacobian determinant used for in multivariable calculus?", "options": ["Change of variables in multiple integrals", "Finding the gradient", "Computing line integrals", "Finding limits"], "correctIndex": 0 },
  { "id": 15, "topic": "Math - Multivariate", "text": "If f(x,y) = x^2y + y^3, what is the partial derivative fx?", "options": ["2xy", "x^2 + 3y^2", "2x", "2xy + y^3"], "correctIndex": 0 },
  { "id": 16, "topic": "Math - Multivariate", "text": "If f(x,y) = x^2y + y^3, what is the partial derivative fy?", "options": ["2xy", "x^2 + 3y^2", "2x", "2xy + 3y"], "correctIndex": 1 },
  { "id": 17, "topic": "Math - Multivariate", "text": "What does the gradient of a scalar function point towards?", "options": ["The direction of steepest ascent", "The direction of steepest descent", "The origin", "The level curve"], "correctIndex": 0 },
  { "id": 18, "topic": "Math - Multivariate", "text": "What is the divergence of a vector field F = (x, y, z)?", "options": ["0", "1", "3", "x+y+z"], "correctIndex": 2 },
  { "id": 19, "topic": "Math - Multivariate", "text": "What is the curl of the gradient of any scalar function?", "options": ["Zero vector", "The scalar function itself", "Gradient of the function", "Undefined"], "correctIndex": 0 },
  { "id": 20, "topic": "Math - Multivariate", "text": "What does the divergence theorem relate?", "options": ["Surface integral and volume integral", "Line integral and surface integral", "Double integral and single integral", "Gradient and curl"], "correctIndex": 0 },
  { "id": 21, "topic": "Math - Multivariate", "text": "What does Stokes' Theorem relate?", "options": ["Line integral and surface integral", "Volume integral and surface integral", "Double integral and single integral", "Gradient and divergence"], "correctIndex": 0 },
  { "id": 22, "topic": "Math - Multivariate", "text": "If Fubini's theorem is applicable, the double integral over [a,b]x[c,d] equals?", "options": ["Integral from a to b of (Integral from c to d of f(x,y) dy) dx", "Integral from a to b of f(x,y) dx", "Integral from c to d of f(x,y) dy", "None of the above"], "correctIndex": 0 },
  { "id": 23, "topic": "Math - Multivariate", "text": "What is the Hessian matrix?", "options": ["A matrix of second-order partial derivatives", "A matrix of first-order partial derivatives", "A matrix of mixed integrals", "The Jacobian of a scalar function"], "correctIndex": 0 },
  { "id": 24, "topic": "Math - Multivariate", "text": "If the Hessian matrix is positive definite at a critical point, the point is a:", "options": ["Local minimum", "Local maximum", "Saddle point", "Inflection point"], "correctIndex": 0 },
  { "id": 25, "topic": "Math - Multivariate", "text": "What is the volume element in spherical coordinates?", "options": ["rho^2 sin(phi) d(rho) d(theta) d(phi)", "rho d(rho) d(theta) d(phi)", "d(rho) d(theta) d(phi)", "rho^2 d(rho) d(theta) d(phi)"], "correctIndex": 0 },
  { "id": 26, "topic": "Math - Multivariate", "text": "Which theorem guarantees that a continuous function on a closed bounded region attains its maximum and minimum?", "options": ["Extreme Value Theorem", "Intermediate Value Theorem", "Fubini's Theorem", "Mean Value Theorem"], "correctIndex": 0 },
  { "id": 27, "topic": "Math - Multivariate", "text": "What is the directional derivative of f(x,y) in the direction of unit vector u?", "options": ["Gradient(f) dot u", "Gradient(f) cross u", "Gradient(f) / |u|", "Gradient(f) + u"], "correctIndex": 0 },
  { "id": 28, "topic": "Math - Multivariate", "text": "Evaluate the double integral of 1 over the region x^2 + y^2 <= 1.", "options": ["pi", "2pi", "1", "pi/2"], "correctIndex": 0 },
  { "id": 29, "topic": "Math - Multivariate", "text": "The chain rule for z = f(x,y), where x = g(t), y = h(t) is:", "options": ["dz/dt = (dz/dx)(dx/dt) + (dz/dy)(dy/dt)", "dz/dt = (dz/dx)(dy/dt) + (dz/dy)(dx/dt)", "dz/dt = (dz/dx) + (dz/dy)", "dz/dt = (dx/dt)(dy/dt)"], "correctIndex": 0 },
  { "id": 30, "topic": "Math - Multivariate", "text": "What is a level curve of a function f(x,y)?", "options": ["A curve where f(x,y) = constant", "A curve where f(x,y) = 0", "A curve where the gradient is zero", "A curve where the derivative is zero"], "correctIndex": 0 },
  { "id": 31, "topic": "Math - Multivariate", "text": "If Fubini's Theorem conditions are violated, can the order of integration matter?", "options": ["Yes, it can yield different results", "No, it is always the same", "Only for polynomials", "Only for trigonometric functions"], "correctIndex": 0 },
  { "id": 32, "topic": "Math - Multivariate", "text": "What is the integral of sin(x)cos(y) over [0,pi]x[0,pi]?", "options": ["0", "1", "2", "pi"], "correctIndex": 2 },
  { "id": 33, "topic": "Math - Multivariate", "text": "For a function to be differentiable at a point, what must be true?", "options": ["The partial derivatives must be continuous in a neighborhood", "The function must be continuous", "The partial derivatives must exist", "The function must be bounded"], "correctIndex": 0 },
  { "id": 34, "topic": "Math - Multivariate", "text": "Which coordinate system is best for integrating over a sphere?", "options": ["Spherical", "Cylindrical", "Cartesian", "Polar"], "correctIndex": 0 },
  { "id": 35, "topic": "Math - Multivariate", "text": "What is the tangent plane to z = f(x,y) at (a,b,f(a,b))?", "options": ["z = f(a,b) + fx(a,b)(x-a) + fy(a,b)(y-b)", "z = f(a,b) + fx(a,b)(x) + fy(a,b)(y)", "z = fx(a,b)x + fy(a,b)y", "z = f(a,b)"], "correctIndex": 0 },

  { "id": 36, "topic": "Coding - C++", "text": "What is the primary difference between a pointer and a reference in C++?", "options": ["Pointers can be reassigned, references cannot", "References allocate memory, pointers do not", "Pointers cannot be null, references can", "References use garbage collection, pointers do not"], "correctIndex": 0 },
  { "id": 37, "topic": "Coding - C++", "text": "What is a virtual function?", "options": ["A function that can be overridden in a derived class", "A function with no body", "A function that is always inline", "A function that cannot be inherited"], "correctIndex": 0 },
  { "id": 38, "topic": "Coding - C++", "text": "What is the purpose of the virtual destructor?", "options": ["To ensure derived class destructors are called correctly", "To prevent memory leaks in base classes", "To delete the vtable", "To make the destructor abstract"], "correctIndex": 0 },
  { "id": 39, "topic": "Coding - C++", "text": "What is the Rule of Three in C++?", "options": ["If a class manages resources, define destructor, copy constructor, and copy assignment", "You must define three constructors", "You can only have three virtual functions", "A class should only have three public methods"], "correctIndex": 0 },
  { "id": 40, "topic": "Coding - C++", "text": "What does `std::unique_ptr` do?", "options": ["Provides exclusive ownership and prevents copying", "Allows shared ownership", "Uses reference counting", "Automatically allocates memory on the stack"], "correctIndex": 0 },
  { "id": 41, "topic": "Coding - C++", "text": "What does `std::move` do?", "options": ["Casts an object to an rvalue reference to enable move semantics", "Moves memory physically", "Deletes the original object", "Copies the object"], "correctIndex": 0 },
  { "id": 42, "topic": "Coding - C++", "text": "What is undefined behavior in C++?", "options": ["Code whose outcome is not defined by the standard", "Code that always crashes", "Code that returns null", "Code that throws an exception"], "correctIndex": 0 },
  { "id": 43, "topic": "Coding - C++", "text": "What is the output of `sizeof(char)` in C++?", "options": ["1", "2", "4", "Depends on the compiler"], "correctIndex": 0 },
  { "id": 44, "topic": "Coding - C++", "text": "What is a pure virtual function?", "options": ["A virtual function declared with `= 0`", "A function with an empty body", "A function that returns void", "A virtual function that calls the base class"], "correctIndex": 0 },
  { "id": 45, "topic": "Coding - C++", "text": "Can an abstract class be instantiated?", "options": ["No", "Yes", "Only if it has a default constructor", "Only if all virtual functions are overridden"], "correctIndex": 0 },
  { "id": 46, "topic": "Coding - C++", "text": "What is the difference between `new` and `malloc`?", "options": ["`new` calls constructors, `malloc` does not", "`malloc` is faster", "`new` is only for arrays", "`malloc` is part of the C++ standard library"], "correctIndex": 0 },
  { "id": 47, "topic": "Coding - C++", "text": "What is a memory leak?", "options": ["Memory that is allocated but never freed", "Memory that is freed twice", "A stack overflow", "A null pointer dereference"], "correctIndex": 0 },
  { "id": 48, "topic": "Coding - C++", "text": "What does the `const` keyword after a member function signify?", "options": ["The function does not modify the object state", "The function returns a const value", "The function cannot be inherited", "The function is static"], "correctIndex": 0 },
  { "id": 49, "topic": "Coding - C++", "text": "What is SFINAE?", "options": ["Substitution Failure Is Not An Error", "Standard Function Interface Not An Error", "Static Function Implementation Not Allowed Exception", "None"], "correctIndex": 0 },
  { "id": 50, "topic": "Coding - C++", "text": "What is the time complexity of `std::map` lookup?", "options": ["O(log n)", "O(1)", "O(n)", "O(n log n)"], "correctIndex": 0 },
  { "id": 51, "topic": "Coding - C++", "text": "What is the time complexity of `std::unordered_map` lookup?", "options": ["O(1) average", "O(log n)", "O(n)", "O(n log n)"], "correctIndex": 0 },
  { "id": 52, "topic": "Coding - C++", "text": "What is a vtable?", "options": ["A table of function pointers used for dynamic dispatch", "A table of virtual memory addresses", "A table of variable types", "A table of constructors"], "correctIndex": 0 },
  { "id": 53, "topic": "Coding - C++", "text": "What is slicing in C++?", "options": ["Assigning a derived class object to a base class object by value, losing derived data", "Accessing an array out of bounds", "Splitting a string", "Removing elements from a vector"], "correctIndex": 0 },
  { "id": 54, "topic": "Coding - C++", "text": "What is the purpose of `std::forward`?", "options": ["Perfect forwarding of arguments", "Moving objects to the heap", "Reversing a container", "Calling a base class method"], "correctIndex": 0 },
  { "id": 55, "topic": "Coding - C++", "text": "What does `explicit` keyword do?", "options": ["Prevents implicit conversions via constructors", "Forces a function to be inline", "Makes a variable public", "Throws an exception on failure"], "correctIndex": 0 },
  { "id": 56, "topic": "Coding - C++", "text": "What is RAII?", "options": ["Resource Acquisition Is Initialization", "Runtime Allocation Is Initialized", "Reference Assignment Is Inherited", "None"], "correctIndex": 0 },
  { "id": 57, "topic": "Coding - C++", "text": "What happens if you delete a pointer twice?", "options": ["Undefined behavior", "Throws an exception", "Returns null", "Safely ignores the second delete"], "correctIndex": 0 },
  { "id": 58, "topic": "Coding - C++", "text": "What is a smart pointer that allows multiple owners?", "options": ["std::shared_ptr", "std::unique_ptr", "std::weak_ptr", "std::auto_ptr"], "correctIndex": 0 },
  { "id": 59, "topic": "Coding - C++", "text": "What does `std::weak_ptr` do?", "options": ["Observes a shared_ptr without affecting reference count", "Prevents memory leaks", "Deletes memory when out of scope", "Creates a circular reference"], "correctIndex": 0 },
  { "id": 60, "topic": "Coding - C++", "text": "What is the output of `std::cout << 1/2;`?", "options": ["0", "0.5", "1", "Compile error"], "correctIndex": 0 },
  { "id": 61, "topic": "Coding - C++", "text": "How do you define a constant expression at compile time in modern C++?", "options": ["constexpr", "const", "define", "static"], "correctIndex": 0 },
  { "id": 62, "topic": "Coding - C++", "text": "What is template specialization?", "options": ["Providing a specific implementation for a particular type", "Creating a template with no types", "Overloading a template function", "Using templates in multiple files"], "correctIndex": 0 },
  { "id": 63, "topic": "Coding - C++", "text": "What does the `override` keyword do?", "options": ["Ensures a function is overriding a virtual base function", "Forces a function to be virtual", "Prevents overriding", "Makes a function static"], "correctIndex": 0 },
  { "id": 64, "topic": "Coding - C++", "text": "What is a lambda expression in C++?", "options": ["An anonymous inline function", "A mathematical constant", "A type of pointer", "A macro"], "correctIndex": 0 },
  { "id": 65, "topic": "Coding - C++", "text": "What does `std::vector::emplace_back` do compared to `push_back`?", "options": ["Constructs the element in-place, avoiding a copy/move", "Always allocates on the heap", "Returns a pointer to the element", "Removes the last element"], "correctIndex": 0 },
  { "id": 66, "topic": "Coding - C++", "text": "What is an lvalue?", "options": ["An expression that refers to a memory location", "A temporary value", "A constant literal", "A function return value"], "correctIndex": 0 },
  { "id": 67, "topic": "Coding - C++", "text": "What is an rvalue?", "options": ["A temporary value that does not have a persistent memory address", "A value on the left side of an assignment", "A global variable", "A reference"], "correctIndex": 0 },
  { "id": 68, "topic": "Coding - C++", "text": "What is the difference between `struct` and `class` in C++?", "options": ["Default access modifier (public vs private)", "Structs cannot have methods", "Classes are faster", "Structs cannot inherit"], "correctIndex": 0 },
  { "id": 69, "topic": "Coding - C++", "text": "Why should you avoid using `using namespace std;` in header files?", "options": ["It pollutes the global namespace of any file including the header", "It slows down compilation", "It causes memory leaks", "It is deprecated"], "correctIndex": 0 },
  { "id": 70, "topic": "Coding - C++", "text": "What does `constexpr` guarantee?", "options": ["Evaluation at compile time when possible", "The variable cannot be modified", "The function is inline", "The code runs faster"], "correctIndex": 0 },

  { "id": 71, "topic": "SEN - Software Engineering", "text": "What is the primary goal of a Feasibility Study?", "options": ["To determine if the project is worth doing", "To write the code", "To test the software", "To design the UI"], "correctIndex": 0 },
  { "id": 72, "topic": "SEN - Software Engineering", "text": "Which SDLC model is best suited for projects with changing requirements?", "options": ["Agile", "Waterfall", "V-Model", "Spiral"], "correctIndex": 0 },
  { "id": 73, "topic": "SEN - Software Engineering", "text": "What does the 'S' in SOLID stand for?", "options": ["Single Responsibility Principle", "Standard Responsibility", "Simple Architecture", "Static Linking"], "correctIndex": 0 },
  { "id": 74, "topic": "SEN - Software Engineering", "text": "What is the purpose of a Use Case diagram?", "options": ["To show interactions between actors and the system", "To show the database schema", "To show the flow of data", "To show class hierarchies"], "correctIndex": 0 },
  { "id": 75, "topic": "SEN - Software Engineering", "text": "Which UML diagram is used to show the static structure of a system?", "options": ["Class Diagram", "Sequence Diagram", "Activity Diagram", "Use Case Diagram"], "correctIndex": 0 },
  { "id": 76, "topic": "SEN - Software Engineering", "text": "What is the Waterfall model known for?", "options": ["Sequential, non-iterative phases", "Continuous integration", "Iterative feedback", "Extreme programming"], "correctIndex": 0 },
  { "id": 77, "topic": "SEN - Software Engineering", "text": "What is a non-functional requirement?", "options": ["System performance and usability constraints", "Features the system must perform", "The database schema", "The UI layout"], "correctIndex": 0 },
  { "id": 78, "topic": "SEN - Software Engineering", "text": "What is regression testing?", "options": ["Testing to ensure new changes didn't break existing features", "Testing the UI design", "Testing the database", "Testing for security flaws"], "correctIndex": 0 },
  { "id": 79, "topic": "SEN - Software Engineering", "text": "What is the purpose of a Version Control System like Git?", "options": ["To track changes and manage collaboration", "To compile code", "To run tests", "To design UI"], "correctIndex": 0 },
  { "id": 80, "topic": "SEN - Software Engineering", "text": "What is a Design Pattern?", "options": ["A reusable solution to a common software design problem", "A specific line of code", "A type of database", "A testing framework"], "correctIndex": 0 },
  { "id": 81, "topic": "SEN - Software Engineering", "text": "Which pattern ensures a class has only one instance?", "options": ["Singleton", "Factory", "Observer", "Adapter"], "correctIndex": 0 },
  { "id": 82, "topic": "SEN - Software Engineering", "text": "What is Technical Feasibility?", "options": ["Can we build it with current technology?", "Can we afford it?", "Will the users accept it?", "Can we finish it on time?"], "correctIndex": 0 },
  { "id": 83, "topic": "SEN - Software Engineering", "text": "In Agile, what is a Sprint?", "options": ["A fixed time period to complete a set of tasks", "A bug in the system", "A final release", "A meeting"], "correctIndex": 0 },
  { "id": 84, "topic": "SEN - Software Engineering", "text": "What is unit testing?", "options": ["Testing individual components in isolation", "Testing the whole system", "Testing the UI", "Testing with the user"], "correctIndex": 0 },
  { "id": 85, "topic": "SEN - Software Engineering", "text": "What is a Sequence Diagram used for?", "options": ["Showing object interactions over time", "Showing class relationships", "Showing data flow", "Showing state changes"], "correctIndex": 0 },
  { "id": 86, "topic": "SEN - Software Engineering", "text": "What is the difference between Verification and Validation?", "options": ["Verification: 'Are we building it right?', Validation: 'Are we building the right thing?'", "Verification is done by users, Validation by developers", "Verification is testing, Validation is coding", "They are the same thing"], "correctIndex": 0 },
  { "id": 87, "topic": "SEN - Software Engineering", "text": "What is a Risk in project management?", "options": ["An uncertain event that could impact the project", "A guaranteed failure", "A type of requirement", "A coding bug"], "correctIndex": 0 },
  { "id": 88, "topic": "SEN - Software Engineering", "text": "What is the primary role of a Product Owner in Scrum?", "options": ["To manage the product backlog and prioritize features", "To write the code", "To run daily standups", "To test the software"], "correctIndex": 0 },
  { "id": 89, "topic": "SEN - Software Engineering", "text": "What does the 'O' in SOLID stand for?", "options": ["Open/Closed Principle", "Object-Oriented", "Operational", "Optimal"], "correctIndex": 0 },
  { "id": 90, "topic": "SEN - Software Engineering", "text": "What is the Open/Closed Principle?", "options": ["Classes should be open for extension but closed for modification", "Code should be open source", "Projects should be closed", "Databases should be open"], "correctIndex": 0 },
  { "id": 91, "topic": "SEN - Software Engineering", "text": "What is a Data Flow Diagram (DFD)?", "options": ["A graphical representation of the flow of data through a system", "A diagram of class hierarchies", "A diagram of database tables", "A diagram of user interactions"], "correctIndex": 0 },
  { "id": 92, "topic": "SEN - Software Engineering", "text": "What is the main advantage of Incremental development?", "options": ["Early delivery of partial functionality", "No testing required", "No planning needed", "Zero bugs"], "correctIndex": 0 },
  { "id": 93, "topic": "SEN - Software Engineering", "text": "What is a code review?", "options": ["A systematic examination of source code by peers", "A meeting to write code", "A bug report", "A design document"], "correctIndex": 0 },
  { "id": 94, "topic": "SEN - Software Engineering", "text": "What is the difference between a bug and a defect?", "options": ["A defect is found before release, a bug is found after", "A bug is a logic error, a defect is a syntax error", "They are the same", "A defect is in hardware, a bug is in software"], "correctIndex": 0 },
  { "id": 95, "topic": "SEN - Software Engineering", "text": "What is Continuous Integration (CI)?", "options": ["Automatically building and testing code on every commit", "Releasing once a year", "Writing code continuously", "Testing manually"], "correctIndex": 0 },
  { "id": 96, "topic": "SEN - Software Engineering", "text": "What does the 'L' in SOLID stand for?", "options": ["Liskov Substitution Principle", "Linear Execution", "Linked List", "Logical Flow"], "correctIndex": 0 },
  { "id": 97, "topic": "SEN - Software Engineering", "text": "What does the Liskov Substitution Principle state?", "options": ["Subtypes must be substitutable for their base types", "All classes must be subclassed", "Interfaces must have one method", "Classes cannot inherit"], "correctIndex": 0 },
  { "id": 98, "topic": "SEN - Software Engineering", "text": "What is a Sprint Retrospective?", "options": ["A meeting to reflect on the past sprint and improve", "A meeting to plan the next sprint", "A daily standup", "A bug report"], "correctIndex": 0 },
  { "id": 99, "topic": "SEN - Software Engineering", "text": "What is black-box testing?", "options": ["Testing without knowledge of internal code structure", "Testing with full knowledge of the code", "Testing the UI in the dark", "Testing hardware"], "correctIndex": 0 },
  { "id": 100, "topic": "SEN - Software Engineering", "text": "What is white-box testing?", "options": ["Testing based on internal code structure", "Testing the UI", "Testing without knowledge of the code", "Testing the database"], "correctIndex": 0 },
  { "id": 101, "topic": "SEN - Software Engineering", "text": "What is the purpose of the SRS (Software Requirements Specification)?", "options": ["To define what the software should do and its constraints", "To write the code", "To design the database", "To test the software"], "correctIndex": 0 },
  { "id": 102, "topic": "SEN - Software Engineering", "text": "What is a prototype?", "options": ["An early sample or model of a product", "A final release", "A test case", "A design pattern"], "correctIndex": 0 },
  { "id": 103, "topic": "SEN - Software Engineering", "text": "What is Extreme Programming (XP)?", "options": ["An agile framework emphasizing pair programming and continuous testing", "A waterfall model variant", "A database management system", "A UI design tool"], "correctIndex": 0 },
  { "id": 104, "topic": "SEN - Software Engineering", "text": "What does the 'I' in SOLID stand for?", "options": ["Interface Segregation Principle", "Internal Isolation", "Inheritance", "Iteration"], "correctIndex": 0 },
  { "id": 105, "topic": "SEN - Software Engineering", "text": "What does the 'D' in SOLID stand for?", "options": ["Dependency Inversion Principle", "Data Flow", "Deployment", "Debugging"], "correctIndex": 0 }
]
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Data\questions.json', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Data\questions.json & pause & exit /b 1 )
echo Writing src\ExamCore\Data\results.json...
powershell -NoProfile -Command "$text = @'"
[
  {
    "TestName": "Advanced Mathematics Exam",
    "StudentName": "Louis",
    "TakenAt": "2026-12-04T10:30:00",
    "Score": 4,
    "Total": 5,
    "TimeUsed": "00:05:12",
    "AutoSubmitted": false,
    "StudentAnswers": { "1": 0, "2": 1, "3": 2, "4": 0, "5": 2 }
  },
  {
    "TestName": "Software Engineering Concepts",
    "StudentName": "Uzo",
    "TakenAt": "2026-12-03T14:15:00",
    "Score": 2,
    "Total": 2,
    "TimeUsed": "00:12:45",
    "AutoSubmitted": false,
    "StudentAnswers": { "9": 0, "10": 0 }
  },
  {
    "TestName": "C++ Dry Code & Memory",
    "StudentName": "Louis",
    "TakenAt": "2026-12-02T09:00:00",
    "Score": 1,
    "Total": 3,
    "TimeUsed": "00:03:20",
    "AutoSubmitted": true,
    "StudentAnswers": { "6": 1, "7": 2, "8": 0 }
  }
]
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Data\results.json', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Data\results.json & pause & exit /b 1 )
echo Writing src\ExamCore\Data\settings.json...
powershell -NoProfile -Command "$text = @'"
{
  "IsDarkMode": true,
  "FileLockPassword": "",
  "LastStudentName": "",
  "LastStudentPhone": ""
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Data\settings.json', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Data\settings.json & pause & exit /b 1 )
echo Writing src\ExamCore\Data\tests.json...
powershell -NoProfile -Command "$text = @'"
[
  {
    "id": 1,
    "name": "Advanced Mathematics Exam",
    "topic": "Maclaurin, Taylor, Multivariate, Fubini",
    "durationMinutes": 30,
    "questionIds": [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35]
  },
  {
    "id": 2,
    "name": "C++ Dry Code & Memory",
    "topic": "Pointers, Virtuals, RAII, Templates",
    "durationMinutes": 45,
    "questionIds": [36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70]
  },
  {
    "id": 3,
    "name": "Software Engineering Concepts",
    "topic": "SDLC, Agile, UML, SOLID",
    "durationMinutes": 20,
    "questionIds": [71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105]
  }
]
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Data\tests.json', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Data\tests.json & pause & exit /b 1 )

echo.
echo [5/6] Writing Documentation...
powershell -NoProfile -Command "$text = @'
# System UML Diagrams
## 1. Use Case Diagram
```mermaid
flowchart LR
    Teacher([Teacher])
    Student([Student])
    Teacher --> ManageBank(Manage Question Bank)
    Teacher --> CreateTests(Create Tests)
    Student --> TakeExam(Take Timed Exam)
    TakeExam --> AutoGrade(Auto-Grade)
