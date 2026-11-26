cmake_minimum_required(VERSION 3.16)

project(algo LANGUAGES CXX)

add_executable(strings
    kmp.cpp
    naive_match.cpp
    test_strings.cpp
)

target_compile_features(strings PRIVATE cxx_std_17)
