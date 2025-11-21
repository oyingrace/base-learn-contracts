// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

contract ErrorTriageExercise {
    /**
     * Finds the difference between each uint with its neighbor (a to b, b to c, etc.)
     * and returns a uint array with the absolute integer difference of each pairing.
     */
    function diffWithNeighbor(
        uint _a,
        uint _b,
        uint _c,
        uint _d
    ) public pure returns (uint[] memory) {
        
       uint[] memory results = new uint[](3);

        results[0] = _a >= _b ? _a - _b : _b - _a;
        results[1] = _b >= _c ? _b - _c : _c - _b;
        results[2] = _c >= _d ? _c - _d : _d - _c;

        return results;
    }

    /**
     * Changes the _base by the value of _modifier. Base is always >= 1000.
     * Modifiers can be between positive and negative 100.
     */
    function applyModifier(
        uint _base,
        int _modifier
    ) public pure returns (uint) {
        // guard: converting uint -> int256 can overflow if _base > int256.max
        require(
            _base <= uint(type(int256).max),
            "base too large to convert to int"
        );

        int256 result = int256(_base) + int256(_modifier);
        require(result >= 0, "Result cannot be negative");

        return uint256(result);
    }

    /**
     * Storage array for popWithReturn and helpers
     */
    uint[] private arr;

    /**
     * Pop the last element from the supplied array, and return the popped value
     */
    function popWithReturn() public returns (uint) {
        require(arr.length > 0, "Array is empty");

        uint value = arr[arr.length - 1];
        arr.pop();
        return value;
    }

    // Utility functions
    function addToArr(uint _num) public {
        arr.push(_num);
    }

    function getArr() public view returns (uint[] memory) {
        return arr;
    }

    function resetArr() public {
        delete arr;
    }
}

