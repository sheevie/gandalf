#include <bits/stdc++.h>
using namespace std;

int main()
{

    int n;

    cin >> n;
    vector<tuple<int, int>> tasks(n);

    for (int i = 0; i < n; i++)
    {
        int a, d;
        cin >> a >> d;

        tasks[i] = {a, d};
    }
    sort(tasks.begin(), tasks.end());

    long long result = 0;
    long long cur = 0;
    for (int i = 0; i < n; i++)
    {
        result += get<1>(tasks[i]) - get<0>(tasks[i]) - cur;
        cur += get<0>(tasks[i]);
    }
    cout << result;
}