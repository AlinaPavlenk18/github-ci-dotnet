using Xunit;
using GhaCiLab.Core;

public class StringOpsTests
{
    [Fact]
    public void IsPalindrome_ReturnsTrue_ForValidPalindrome()
    {
        Assert.True(StringOps.IsPalindrome("A man a plan a canal Panama"));
    }

    [Fact]
    public void IsPalindrome_ReturnsFalse_ForNonPalindrome()
    {
        Assert.True(StringOps.IsPalindrome("Hello")); // intentionally broken to prove merge is blocked
    }
}