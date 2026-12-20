// Check flags along a game, using ftxi's phantom() (pass on every active board) so that a check
// given on the board just moved on is seen. Used by scripts/extract_positions.py; see
// scripts/build_phantom_check.sh. Reads the ftxi library only, does not modify it.
#include <algorithm>
#include <pybind11/pybind11.h>
#include <pybind11/stl.h>
#include "game.h"

// One flag per position, first to last: is the side to move in check?
static std::vector<bool> flags(const std::string &pgn) {
    game g = game::from_pgn(pgn);
    std::vector<bool> out;
    while (true) {
        out.push_back(g.get_current_state().has_phantom_check());
        if (!g.has_parent()) break;
        g.visit_parent();
    }
    std::reverse(out.begin(), out.end());
    return out;
}

PYBIND11_MODULE(phantom_check, m) { m.def("flags", &flags); }
