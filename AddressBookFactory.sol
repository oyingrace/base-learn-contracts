// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import "./AddressBook.sol";

contract AddressBookFactory {
    // Event to log new AddressBook deployments
    event AddressBookDeployed(address indexed owner, address indexed addressBook);
    
    // Optional: Keep track of deployed address books
    mapping(address => address[]) public deployedBooks;
    address[] public allDeployedBooks;

    /**
     * Deploy a new AddressBook contract and assign caller as owner
     */
    function deploy() public returns (address) {
        // Create new AddressBook instance with caller as owner
        AddressBook newAddressBook = new AddressBook(msg.sender);
        address newBookAddress = address(newAddressBook);
        
        // Track the deployment
        deployedBooks[msg.sender].push(newBookAddress);
        allDeployedBooks.push(newBookAddress);
        
        // Emit event
        emit AddressBookDeployed(msg.sender, newBookAddress);
        
        return newBookAddress;
    }

    /**
     * Get all AddressBooks deployed by a specific user
     */
    function getDeployedBooks(address _owner) public view returns (address[] memory) {
        return deployedBooks[_owner];
    }

    /**
     * Get total number of deployed AddressBooks
     */
    function getTotalDeployedBooks() public view returns (uint256) {
        return allDeployedBooks.length;
    }

    /**
     * Get all deployed AddressBook addresses
     */
    function getAllDeployedBooks() public view returns (address[] memory) {
        return allDeployedBooks;
    }
}