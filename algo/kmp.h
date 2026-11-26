#pragma once

#include <vector>
#include <string>

std::vector<std::size_t> kmp(
    const std::string &pattern,
    const std::string &text);