#include <string>
#include <vector>
#include <iostream>
#include "kmp.h"
#include "naive_match.h"

std::string match_str(const std::vector<std::size_t> &match)
{
    std::string result;
    for (int n : match)
    {
        result += result.size() ? ", " + std::to_string(n) : std::to_string(n);
    }
    return "[" + result + "]";
}

bool test_naive_match(
    std::string pattern,
    std::string text,
    std::vector<std::size_t> expected)
{
    bool result = true;

    std::vector<std::size_t> matches = kmp(pattern, text);

    if (expected.size() != matches.size())
    {
        result = false;
    }
    else
    {
        for (int i = 0; i < matches.size(); i++)
        {
            if (matches[i] != expected[i])
            {
                result = false;
            }
        }
    }

    std::cout << pattern + ", " + text + ": " + match_str(matches) + (result ? "" : " (expected) " + match_str(expected)) << '\n';

    return result;
}

bool report(
    const std::string &pattern,
    const std::string &text,
    const std::vector<std::size_t> &expected,
    const std::vector<std::size_t> &actual)
{
    bool result = expected == actual;
    std::cout << pattern + ", " + text + ": " + match_str(actual) + (result ? "" : " (expected) " + match_str(expected)) << '\n';
    return result;
}

bool test_naive()
{
    bool result = test_naive_match("abc", "abc", {0});
    result &= test_naive_match("abc", "pabc", {1});
    result &= test_naive_match("pabc", "abc", {});
    result &= test_naive_match("abc", "abcabc", {0, 3});
    result &= test_naive_match("aba", "ababa", {0, 2});
    result &= test_naive_match("aaaaa", "aaaaaaaabaa", {0, 1, 2, 3});
    return result;
}

bool test_kmp_vs_naive(const std::string &pattern, const std::string &text)
{
    return report(
        pattern, text, naive_match(pattern, text), kmp(pattern, text));
}

bool test_kmp()
{
    return test_kmp_vs_naive("asdasd", "asdasasdasdddd");
}

int main()
{
    bool result = test_naive() && test_kmp();
    return result ? 0 : 1;
}