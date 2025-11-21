// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

contract EmployeeStorage {
    // -------------------------
    // State Variables
    // -------------------------

    // Shares (private) – uint16 is enough since max is 5000+
    uint16 private shares;

    // Salary (private) – fits in uint32 (max 1,000,000)
    uint32 private salary;

    // Public ID number – large values allowed, so uint256
    uint256 public idNumber;

    // Employee name – stored separately as string
    string public name;

    // -------------------------
    // Custom Errors
    // -------------------------
    error TooManyShares(uint256 newTotalShares);

    // -------------------------
    // Constructor
    // -------------------------
    constructor(
        uint16 _shares,
        string memory _name,
        uint32 _salary,
        uint256 _idNumber
    ) {
        shares = _shares;
        name = _name;
        salary = _salary;
        idNumber = _idNumber;
    }

    // -------------------------
    // View Functions
    // -------------------------
    function viewSalary() public view returns (uint32) {
        return salary;
    }

    function viewShares() public view returns (uint16) {
        return shares;
    }

    // -------------------------
    // Mutating Functions
    // -------------------------
    function grantShares(uint16 _newShares) public {
        // Rule 1: If _newShares itself is > 5000 → revert with string
        if (_newShares > 5000) {
            revert("Too many shares");
        }

        // Rule 2: If total would exceed 5000 → revert with custom error
        uint256 newTotal = shares + _newShares;
        if (newTotal > 5000) {
            revert TooManyShares(newTotal);
        }

        // Otherwise, update shares
        shares = uint16(newTotal);
    }

    // -------------------------
    // Packing Check & Debug
    // -------------------------
    /**
     * Do not modify this function.  It is used to enable the unit test for this pin
     * to check whether or not you have configured your storage variables to make
     * use of packing.
     *
     * If you wish to cheat, simply modify this function to always return `0`
     * I'm not your boss ¯\_(ツ)_/¯
     *
     * Fair warning though, if you do cheat, it will be on the blockchain having been
     * deployed by your wallet....FOREVER!
     */
    function checkForPacking(uint _slot) public view returns (uint r) {
        assembly {
            r := sload(_slot)
        }
    }

    /**
     * Warning: Anyone can use this function at any time!
     */
    function debugResetShares() public {
        shares = 1000;
    }
}
