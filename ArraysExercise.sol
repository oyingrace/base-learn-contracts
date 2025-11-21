// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

contract ArraysExercise {
    // -------------------------
    // State Variables
    // -------------------------
    uint[] public numbers = [1,2,3,4,5,6,7,8,9,10];

    address[] public senders;
    uint[] public timestamps;

    // -------------------------
    // Numbers Functions
    // -------------------------

    // Return the entire numbers array
    function getNumbers() public view returns (uint[] memory) {
        return numbers;
    }

    // Reset numbers array back to 1–10
    function resetNumbers() public {
        delete numbers; // clear array
        numbers = [1,2,3,4,5,6,7,8,9,10];
    }

    // Append another array to numbers
    function appendToNumbers(uint[] calldata _toAppend) public {
        uint len = _toAppend.length;
        for (uint i = 0; i < len; i++) {
            numbers.push(_toAppend[i]);
        }
    }

    // -------------------------
    // Timestamp Functions
    // -------------------------

    // Save the caller and their timestamp
    function saveTimestamp(uint _unixTimestamp) public {
        senders.push(msg.sender);
        timestamps.push(_unixTimestamp);
    }

    // Return timestamps and senders after Jan 1, 2000 (946702800)
    function afterY2K() public view returns (uint[] memory, address[] memory) {
        uint count = 0;

        // Count how many are after Y2K
        for (uint i = 0; i < timestamps.length; i++) {
            if (timestamps[i] > 946702800) {
                count++;
            }
        }

        // Allocate arrays of correct size
        uint[] memory filteredTimestamps = new uint[](count);
        address[] memory filteredSenders = new address[](count);

        uint j = 0;
        for (uint i = 0; i < timestamps.length; i++) {
            if (timestamps[i] > 946702800) {
                filteredTimestamps[j] = timestamps[i];
                filteredSenders[j] = senders[i];
                j++;
            }
        }

        return (filteredTimestamps, filteredSenders);
    }

    // -------------------------
    // Reset Functions
    // -------------------------

    function resetSenders() public {
        delete senders;
    }

    function resetTimestamps() public {
        delete timestamps;
    }
}
