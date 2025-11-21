// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import "@openzeppelin/contracts/access/Ownable.sol";

contract AddressBook is Ownable {
    struct Contact {
        uint256 id;
        string firstName;
        string lastName;
        uint256[] phoneNumbers;
    }

    // Custom error for contact not found
    error ContactNotFound(uint256 id);

    // Storage for contacts
    mapping(uint256 => Contact) private contacts;
    
    // Array to keep track of all contact IDs for getAllContacts function
    uint256[] private contactIds;
    
    // Counter for generating unique contact IDs
    uint256 private nextContactId = 1;

    // Constructor to set the initial owner
    constructor(address initialOwner) Ownable(initialOwner) {}

    /**
     * Add a new contact (only owner can call this)
     */
    function addContact(
        string memory _firstName,
        string memory _lastName,
        uint256[] memory _phoneNumbers
    ) public onlyOwner {
        uint256 contactId = nextContactId;
        nextContactId++;

        contacts[contactId] = Contact({
            id: contactId,
            firstName: _firstName,
            lastName: _lastName,
            phoneNumbers: _phoneNumbers
        });

        contactIds.push(contactId);
    }

    /**
     * Delete a contact by ID (only owner can call this)
     */
    function deleteContact(uint256 _id) public onlyOwner {
        // Check if contact exists
        if (bytes(contacts[_id].firstName).length == 0) {
            revert ContactNotFound(_id);
        }

        // Delete the contact
        delete contacts[_id];

        // Remove from contactIds array
        for (uint256 i = 0; i < contactIds.length; i++) {
            if (contactIds[i] == _id) {
                // Move last element to current position and pop
                contactIds[i] = contactIds[contactIds.length - 1];
                contactIds.pop();
                break;
            }
        }
    }

    /**
     * Get a specific contact by ID
     */
    function getContact(uint256 _id) public view returns (Contact memory) {
        // Check if contact exists
        if (bytes(contacts[_id].firstName).length == 0) {
            revert ContactNotFound(_id);
        }
        
        return contacts[_id];
    }

    /**
     * Get all contacts
     */
    function getAllContacts() public view returns (Contact[] memory) {
        Contact[] memory allContacts = new Contact[](contactIds.length);
        
        for (uint256 i = 0; i < contactIds.length; i++) {
            allContacts[i] = contacts[contactIds[i]];
        }
        
        return allContacts;
    }

    /**
     * Get the total number of contacts
     */
    function getContactCount() public view returns (uint256) {
        return contactIds.length;
    }
}