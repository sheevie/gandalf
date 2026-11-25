#include <vector>
#include <string>
#include <iostream>

std::vector<std::size_t> build_lps(const std::string &pattern)
{
    std::vector<std::size_t> lps = {0};
    size_t j = 0;
    for (size_t i = 1; i < pattern.size(); i++)
    {
        while (j > 0 && pattern[i] != pattern[j])
        {
            j = lps[j - 1];
        }
        if (pattern[i] == pattern[j])
            j++;

        lps.push_back(j);
    }
    return lps;
}

std::vector<std::size_t> kmp(const std::string &pattern, const std::string &text)
{
    auto lps = build_lps(pattern);

    for (auto l : lps)
    {
        std::cout << l << " ";
    }
    std::cout << '\n';

    std::vector<std::size_t> result;
    size_t j = 0;
    for (size_t i = 0; i < text.size(); i++)
    {
        while (j > 0 && text[i] != pattern[j])
        {
            j = lps[j - 1];
        }
        if (text[i] == pattern[j])
            j++;

        if (j == pattern.size())
        {
            result.push_back(i - j + 1);
            j = lps[j - 1];
        }
    }
    return result;
}

std::string match_str(const std::vector<std::size_t> &match)
{
    std::string result;
    for (int n : match)
    {
        result += result.size() ? ", " + std::to_string(n) : std::to_string(n);
    }
    return "[" + result + "]";
}
bool test_naive_match(std::string pattern, std::string text, std::vector<std::size_t> expected)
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

int main()
{
    bool result = test_naive_match("abc", "abc", {0});
    result &= test_naive_match("abc", "pabc", {1});
    result &= test_naive_match("pabc", "abc", {});
    result &= test_naive_match("abc", "abcabc", {0, 3});
    result &= test_naive_match("aba", "ababa", {0, 2});
    result &= test_naive_match("aaaaa", "aaaaaaaabaa", {0, 1, 2, 3});

    return result ? 0 : 1;
}