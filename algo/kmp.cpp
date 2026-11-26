#include "kmp.h"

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
