// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

contract ControlStructures {
    error AfterHours(uint256 providedTime);

    // FizzBuzz
    function fizzBuzz(uint _number) public pure returns (string memory) {
        if (_number % 3 == 0 && _number % 5 == 0) return "FizzBuzz";
        if (_number % 3 == 0) return "Fizz";
        if (_number % 5 == 0) return "Buzz";
        return "Splat";
    }

    // Do Not Disturb
    function doNotDisturb(uint _time) public pure returns (string memory) {
        // Panic if time >= 2400
        if (_time >= 2400) {
            // assert triggers a runtime Panic (Solidity Panic(uint256) with code 0x01)
            assert(false);
        }

        // Revert with custom error if after hours (>2200 or <800)
        if (_time > 2200 || _time < 800) {
            revert AfterHours(_time);
        }

        // Revert if lunch time
        if (_time >= 1200 && _time <= 1259) {
            revert("At lunch!");
        }

        // Valid return ranges
        if (_time >= 800 && _time <= 1199) return "Morning!";
        if (_time >= 1300 && _time <= 1799) return "Afternoon!";
        if (_time >= 1800 && _time <= 2200) return "Evening!";

        // Fallback (shouldn't be hit)
        revert("Invalid time");
    }
}
