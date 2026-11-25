#include <vector>
#include <string>
#include <iostream>

std::vector<std::size_t> naive_match(const std::string &pattern, const std::string &text)
{
    std::vector<std::size_t> result;

    for (std::size_t i = 0; i < text.size(); i++)
    {
        bool match = true;
        for (std::size_t j = 0; j < pattern.size(); j++)
        {
            if (i + j >= text.size() || pattern[j] != text[i + j])
            {
                match = false;
                break;
            }
        }
        if (match)
        {
            result.push_back(i);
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

    std::vector<std::size_t> matches = naive_match(pattern, text);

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