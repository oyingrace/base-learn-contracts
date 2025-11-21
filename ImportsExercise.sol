// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

// ----------------- SillyStringUtils Library -----------------
library SillyStringUtils {
    struct Haiku {
        string line1;
        string line2;
        string line3;
    }

    function shruggie(string memory _input) internal pure returns (string memory) {
        return string.concat(_input, unicode" 🤷");
    }
}

// ----------------- ImportsExercise Contract -----------------
contract ImportsExercise {
    using SillyStringUtils for string;

    // Public instance of Haiku
    SillyStringUtils.Haiku public haiku;

    // Save a haiku into storage
    function saveHaiku(
        string memory _line1,
        string memory _line2,
        string memory _line3
    ) public {
        haiku = SillyStringUtils.Haiku(_line1, _line2, _line3);
    }

    // Return haiku as a Haiku type (struct)
    function getHaiku() public view returns (SillyStringUtils.Haiku memory) {
        return haiku;
    }

    // Return a modified haiku with shruggie added to line3
    function shruggieHaiku() public view returns (SillyStringUtils.Haiku memory) {
        // Do not modify storage; return a new Haiku
        return SillyStringUtils.Haiku({
            line1: haiku.line1,
            line2: haiku.line2,
            line3: SillyStringUtils.shruggie(haiku.line3)
        });
    }
}
