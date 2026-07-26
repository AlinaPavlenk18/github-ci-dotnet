namespace GhaCiLab.Core;

public static class StringOps
{
    public static bool IsPalindrome(string input)
    {
        var cleaned = new string(input.ToLower().Where(char.IsLetterOrDigit).ToArray());
        var reversed = new string(cleaned.Reverse().ToArray());
        return cleaned == reversed;
    }
}