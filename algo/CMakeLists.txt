cmake_minimum_required(VERSION 3.16)

project(string_match LANGUAGES CXX)

add_executable(strings
    string_match.cpp
)

target_compile_features(strings PRIVATE cxx_std_17)
