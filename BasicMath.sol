// SPDX-License-Identifier: MIT

pragma solidity ^0.8.29;

contract BasicMath {

    // Adder function
    function adder(uint _a, uint _b) public pure returns (uint sum, bool error) {
        unchecked {
            uint result = _a + _b;
            // Overflow check: if result < _a, overflow happened
            if (result < _a) {
                return (0, true);
            }
            return (result, false);
        }
    }

    // Subtractor function
    function subtractor(uint _a, uint _b) public pure returns (uint difference, bool error) {
        unchecked {
            // Underflow check: if _b > _a, underflow will occur
            if (_b > _a) {
                return (0, true);
            }
            return (_a - _b, false);
        }
    }
}
