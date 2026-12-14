#include <bits/stdc++.h>
using namespace std;

int main()
{
    int n;
    cin >> n;

    if ((1ll * n * (n + 1)) % 4)
    {
        cout << "NO" << "\n";
        return 0;
    }

    int extra = (n % 2) ? (n + 1) / 2 : 0;
    bool found_extra = false;
    bool flag = false;

    vector<int> a, b;

    for (int i = 0; i < n / 2; i++)
    {
        if (!found_extra && (i + 1 + extra == n - i))
        {
            a.push_back(extra);
            a.push_back(i + 1);
            b.push_back(n - i);
            found_extra = true;
        }
        else
        {
            auto &cur = flag ? a : b;
            flag = !flag;
            cur.push_back(i + 1);
            cur.push_back(n - i);
        }
    }

    if (!found_extra && extra)
    {
        cout << "NO\n";
        return 0;
    }

    cout << "YES\n";
    cout << a.size() << "\n";
    for (auto n : a)
    {
        cout << n << " ";
    }
    cout << "\n";
    cout << b.size() << "\n";
    for (auto n : b)
    {
        cout << n << " ";
    }
    cout << "\n";
}