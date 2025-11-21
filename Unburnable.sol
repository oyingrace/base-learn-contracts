// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

contract UnburnableToken {
    // Public storage variables
    mapping(address => uint256) public balances;
    uint256 public totalSupply;
    uint256 public totalClaimed;
    
    // Additional storage for tracking claims
    mapping(address => bool) private hasClaimed;
    
    // Constants
    uint256 private constant CLAIM_AMOUNT = 1000;
    uint256 private constant TOTAL_SUPPLY_AMOUNT = 100_000_000;
    
    // Custom errors
    error TokensClaimed();
    error AllTokensClaimed();
    error UnsafeTransfer(address recipient);
    error InsufficientBalance();
    
    // Events
    event Claim(address indexed claimant, uint256 amount);
    event Transfer(address indexed from, address indexed to, uint256 amount);
    
    /**
     * Constructor - sets total supply to 100,000,000 tokens
     */
    constructor() {
        totalSupply = TOTAL_SUPPLY_AMOUNT;
        totalClaimed = 0;
    }
    
    /**
     * Claim function - allows wallets to claim 1000 tokens once
     */
    function claim() public {
        // Check if all tokens have been claimed
        if (totalClaimed >= totalSupply) {
            revert AllTokensClaimed();
        }
        
        // Check if this wallet has already claimed
        if (hasClaimed[msg.sender]) {
            revert TokensClaimed();
        }
        
        // Check if there are enough tokens left to claim
        if (totalClaimed + CLAIM_AMOUNT > totalSupply) {
            revert AllTokensClaimed();
        }
        
        // Mark as claimed and update balances
        hasClaimed[msg.sender] = true;
        balances[msg.sender] += CLAIM_AMOUNT;
        totalClaimed += CLAIM_AMOUNT;
        
        emit Claim(msg.sender, CLAIM_AMOUNT);
    }
    
    /**
     * Safe transfer function - transfers tokens with safety checks
     */
    function safeTransfer(address _to, uint256 _amount) public {
        // Check if recipient is zero address
        if (_to == address(0)) {
            revert UnsafeTransfer(_to);
        }
        
        // Check if recipient has ETH balance > 0
        if (_to.balance == 0) {
            revert UnsafeTransfer(_to);
        }
        
        // Check if sender has sufficient balance
        if (balances[msg.sender] < _amount) {
            revert InsufficientBalance();
        }
        
        // Perform the transfer
        balances[msg.sender] -= _amount;
        balances[_to] += _amount;
        
        emit Transfer(msg.sender, _to, _amount);
    }
    
    /**
     * Check if an address has already claimed tokens
     */
    function hasClaimedTokens(address _address) public view returns (bool) {
        return hasClaimed[_address];
    }
    
    /**
     * Get remaining tokens available for claiming
     */
    function getRemainingTokens() public view returns (uint256) {
        return totalSupply - totalClaimed;
    }
    
    /**
     * Get number of potential claims remaining
     */
    function getRemainingClaims() public view returns (uint256) {
        return (totalSupply - totalClaimed) / CLAIM_AMOUNT;
    }
    
    /**
     * Get balance of a specific address
     */
    function getBalance(address _address) public view returns (uint256) {
        return balances[_address];
    }
}