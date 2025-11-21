// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

contract FavoriteRecords {
    // -------------------------
    // State Variables
    // -------------------------

    // Mapping of approved album names
    mapping(string => bool) public approvedRecords;

    // List of approved album names (to allow iteration)
    string[] private approvedList;

    // Mapping of user address → (album name → favorited)
    mapping(address => mapping(string => bool)) private userFavorites;

    // For easy retrieval of a user's list
    mapping(address => string[]) private userFavoritesList;

    // -------------------------
    // Custom Errors
    // -------------------------
    error NotApproved(string albumName);

    // -------------------------
    // Constructor
    // -------------------------
    constructor() {
        // Preload approved albums
        _addApproved("Thriller");
        _addApproved("Back in Black");
        _addApproved("The Bodyguard");
        _addApproved("The Dark Side of the Moon");
        _addApproved("Their Greatest Hits (1971-1975)");
        _addApproved("Hotel California");
        _addApproved("Come On Over");
        _addApproved("Rumours");
        _addApproved("Saturday Night Fever");
    }

    // Helper to add approved albums
    function _addApproved(string memory albumName) internal {
        approvedRecords[albumName] = true;
        approvedList.push(albumName);
    }

    // -------------------------
    // View Functions
    // -------------------------

    // Return all approved albums
    function getApprovedRecords() public view returns (string[] memory) {
        return approvedList;
    }

    // Return all favorites of a user
    function getUserFavorites(address user) public view returns (string[] memory) {
        return userFavoritesList[user];
    }

    // -------------------------
    // Mutating Functions
    // -------------------------

    // Add a record to favorites
    function addRecord(string memory albumName) public {
        if (!approvedRecords[albumName]) {
            revert NotApproved(albumName);
        }

        // If not already in user favorites, add it
        if (!userFavorites[msg.sender][albumName]) {
            userFavorites[msg.sender][albumName] = true;
            userFavoritesList[msg.sender].push(albumName);
        }
    }

    // Reset all favorites for the sender
    function resetUserFavorites() public {
        string[] storage favs = userFavoritesList[msg.sender];

        // Clear userFavorites mapping
        for (uint i = 0; i < favs.length; i++) {
            userFavorites[msg.sender][favs[i]] = false;
        }

        // Clear array
        delete userFavoritesList[msg.sender];
    }
}
