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
