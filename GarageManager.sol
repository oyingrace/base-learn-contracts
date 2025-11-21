// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

contract GarageManager {
    // ========== STORAGE ==========
    struct Car {
        string make;
        string model;
        string color;
        uint256 numberOfDoors;
    }

    // Mapping of user address to their garage (list of cars)
    mapping(address => Car[]) public garage;

    // Custom error for invalid index
    error BadCarIndex(uint256 index);

    // ========== FUNCTIONS ==========

    /// @notice Add a car to the caller's garage
    /// @param make Car manufacturer
    /// @param model Car model
    /// @param color Car color
    /// @param numberOfDoors Number of doors
    function addCar(
        string memory make,
        string memory model,
        string memory color,
        uint256 numberOfDoors
    ) external {
        garage[msg.sender].push(Car(make, model, color, numberOfDoors));
    }

    /// @notice Get all cars owned by the caller
    /// @return Array of cars
    function getMyCars() external view returns (Car[] memory) {
        return garage[msg.sender];
    }

    /// @notice Get all cars owned by a specific user
    /// @param user The address of the user
    /// @return Array of cars
    function getUserCars(address user) external view returns (Car[] memory) {
        return garage[user];
    }

    /// @notice Update a car in the caller's garage
    /// @param index The index of the car to update
    /// @param make Updated make
    /// @param model Updated model
    /// @param color Updated color
    /// @param numberOfDoors Updated number of doors
    function updateCar(
        uint256 index,
        string memory make,
        string memory model,
        string memory color,
        uint256 numberOfDoors
    ) external {
        if (index >= garage[msg.sender].length) {
            revert BadCarIndex(index);
        }
        garage[msg.sender][index] = Car(make, model, color, numberOfDoors);
    }

    /// @notice Reset the caller's garage (delete all cars)
    function resetMyGarage() external {
        delete garage[msg.sender];
    }
}
