#include <bits/stdc++.h>
using namespace std;

int main()
{
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n, x;
    cin >> n >> x;
    vector<int> nums(n);

    for (int i = 0; i < n; i++)
    {
        cin >> nums[i];
    }

    map<int, int> map;
    for (int i = 0; i < n; i++)
    {
        if (map.count(nums[i]))
        {
            cout << map[nums[i]] + 1 << " " << i + 1;
            return 0;
        }
        map[x - nums[i]] = i;
    }

    cout << "IMPOSSIBLE";
    return 0;
}