#include <bits/stdc++.h>
using namespace std;

int main()
{
    int n;
    cin >> n;
    long mod = 1'000'000'000 + 7;

    long long result = 1;
    for (int i = 0; i < n; i++)
    {
        result = (result * 2) % mod;
    }

    cout << result << "\n";
}