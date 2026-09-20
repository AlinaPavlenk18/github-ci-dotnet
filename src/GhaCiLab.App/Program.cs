using GhaCiLab.Core;

var version = Environment.GetEnvironmentVariable("APP_VERSION") ?? "unknown";
Console.WriteLine($"App version: {version}");
Console.WriteLine($"IsPalindrome(racecar) = {StringOps.IsPalindrome("racecar")}");