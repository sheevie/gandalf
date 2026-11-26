#include "naive_match.h"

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