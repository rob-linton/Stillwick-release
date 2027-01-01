// Offline scalar oracle. Read chronological rows, never the packed GPU
// buffer. At each tier print cumulative totals over the completed cases.
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>

struct Day {
    int households, reserves, exposed, waiting, orders, completed, repairs, worn, closed;
};
using History = std::array<Day, 30>;
struct Count {
    std::int64_t cleared = 0, strained = 0, lost = 0;
};
using Counts = std::array<Count, 4>;

// Work through each complete shock in chronological order. Margins may
// recover. Household strain remembers a shortfall at *any* earlier date.
static void run(const History& history, Counts& sums, int cart, int crew, int wear, int pantry,
                int wages, int relief, bool parts, bool demand, bool absence, bool delayed) {
    int backlog = 0, worst_margin = 0, lost = 0;
    const int spare = ((7 - crew) + (7 - cart)) / 7;
    int day = 0, checkpoint = 0;
    for (const Day& d : history) {
        ++day;
        const int missing = crew + (absence && day > 7 ? 2 : 0);
        int hours = d.orders * cart + d.completed * missing + d.worn * wear;
        if (parts && day <= 3) hours += 6 * d.repairs;
        backlog += hours / 12;
        backlog = std::max(backlog - spare, 0);
        lost += d.closed + std::min(96, 12 * backlog);

        const int meals = pantry + (demand && day > 3);
        const int help = delayed && day > 14 ? std::max(relief - 2, 0) : relief;
        const int margin = d.households * (1 - wages) + d.reserves * (wages + help)
                           - d.exposed * meals - d.waiting * missing;
        worst_margin = std::min(worst_margin, margin);
        if (day == 3 || day == 7 || day == 14 || day == 30) {
            Count& result = sums[checkpoint++];
            result.cleared += (backlog == 0);
            result.strained += (worst_margin < 0);
            result.lost += lost;
        }
    }
}

static void enumerate(const History& history) {
    Counts sums{};
    int block = 0;
    // Six independently varied eight-level stresses and sixteen sets of
    // calendar shocks. No reliance on shader indexing or reduction order.
    for (bool delayed : {false, true})
    for (bool absence : {false, true})
    for (bool demand : {false, true})
    for (bool parts : {false, true}) {
        for (int cart = 0; cart < 8; ++cart)
        for (int crew = 0; crew < 8; ++crew)
        for (int wear = 0; wear < 8; ++wear)
        for (int pantry = 0; pantry < 8; ++pantry)
        for (int wages = 0; wages < 8; ++wages)
        for (int relief = 0; relief < 8; ++relief)
            run(history, sums, cart, crew, wear, pantry, wages, relief, parts, demand, absence, delayed);

        ++block;
        if (block == 1 || block == 4 || block == 8 || block == 16) {
            std::cout << block * 262144;
            for (const auto& point : sums)
                std::cout << ' ' << point.cleared << ' ' << point.strained << ' ' << point.lost;
            std::cout << '\n';
        }
    }
}

int main() {
    int count;
    if (!(std::cin >> count) || count < 2 || count > 8) return 1;
    for (int i = 0; i < count; ++i) {
        History history;
        for (Day& d : history) {
            if (!(std::cin >> d.households >> d.reserves >> d.exposed >> d.waiting >> d.orders
                  >> d.completed >> d.repairs >> d.worn >> d.closed)) return 2;
        }
        enumerate(history);
    }
}
