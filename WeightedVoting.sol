// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/utils/structs/EnumerableSet.sol";

contract WeightedVoting is ERC20 {
    using EnumerableSet for EnumerableSet.AddressSet;
    
    // Maximum supply constant
    uint256 public constant maxSupply = 1_000_000;
    
    // Claim amount per wallet
    uint256 private constant CLAIM_AMOUNT = 100;
    
    // Track claimed addresses
    mapping(address => bool) private hasClaimed;
    
    // Custom errors
    error TokensClaimed();
    error AllTokensClaimed();
    error NoTokensHeld();
    error QuorumTooHigh(uint256 quorum);
    error AlreadyVoted();
    error VotingClosed();
    
    // Vote enum
    enum Vote {
        AGAINST,
        FOR,
        ABSTAIN
    }
    
    // Issue struct - variables must be in this exact order for tests
    struct Issue {
        EnumerableSet.AddressSet voters;
        string issueDesc;
        uint256 votesFor;
        uint256 votesAgainst;
        uint256 votesAbstain;
        uint256 totalVotes;
        uint256 quorum;
        bool passed;
        bool closed;
    }
    
    // Return struct for getIssue (without EnumerableSet)
    struct ReturnableIssue {
        address[] voters;
        string issueDesc;
        uint256 votesFor;
        uint256 votesAgainst;
        uint256 votesAbstain;
        uint256 totalVotes;
        uint256 quorum;
        bool passed;
        bool closed;
    }
    
    // Storage
    Issue[] private issues;
    
    // Events
    event Claimed(address indexed claimant, uint256 amount);
    event IssueCreated(uint256 indexed issueId, string description, uint256 quorum);
    event Voted(uint256 indexed issueId, address indexed voter, Vote vote, uint256 weight);
    event IssueResolved(uint256 indexed issueId, bool passed);
    
    /**
     * Constructor - Initialize ERC-20 and burn zeroeth element
     */
    constructor() ERC20("WeightedVoting", "WV") {
        // Create and "burn" the zeroeth element
        issues.push();
        // The zeroeth element will have default values (empty)
    }
    
    /**
     * Claim function - allows wallets to claim 100 tokens once
     */
    function claim() public {
        // Check if all tokens have been claimed
        if (totalSupply() >= maxSupply) {
            revert AllTokensClaimed();
        }
        
        // Check if this wallet has already claimed
        if (hasClaimed[msg.sender]) {
            revert TokensClaimed();
        }
        
        // Check if there are enough tokens left to claim
        if (totalSupply() + CLAIM_AMOUNT > maxSupply) {
            revert AllTokensClaimed();
        }
        
        // Mark as claimed and mint tokens
        hasClaimed[msg.sender] = true;
        _mint(msg.sender, CLAIM_AMOUNT);
        
        emit Claimed(msg.sender, CLAIM_AMOUNT);
    }
    
    /**
     * Create Issue - allows token holders to create voting issues
     */
    function createIssue(string calldata _description, uint256 _quorum) external returns (uint256) {
        // Check if user holds tokens (must be before quorum check per requirements)
        if (balanceOf(msg.sender) == 0) {
            revert NoTokensHeld();
        }
        
        // Check if quorum is not greater than current total supply
        if (_quorum > totalSupply()) {
            revert QuorumTooHigh(_quorum);
        }
        
        // Create new issue
        issues.push();
        uint256 issueId = issues.length - 1;
        
        Issue storage newIssue = issues[issueId];
        newIssue.issueDesc = _description;
        newIssue.quorum = _quorum;
        // Other fields are initialized to default values (0/false)
        
        emit IssueCreated(issueId, _description, _quorum);
        
        return issueId;
    }
    
    /**
     * Get Issue - returns all issue data except EnumerableSet
     */
    function getIssue(uint256 _id) external view returns (ReturnableIssue memory) {
        require(_id < issues.length, "Issue does not exist");
        
        Issue storage issue = issues[_id];
        
        // Convert EnumerableSet to array
        uint256 voterCount = issue.voters.length();
        address[] memory votersArray = new address[](voterCount);
        for (uint256 i = 0; i < voterCount; i++) {
            votersArray[i] = issue.voters.at(i);
        }
        
        return ReturnableIssue({
            voters: votersArray,
            issueDesc: issue.issueDesc,
            votesFor: issue.votesFor,
            votesAgainst: issue.votesAgainst,
            votesAbstain: issue.votesAbstain,
            totalVotes: issue.totalVotes,
            quorum: issue.quorum,
            passed: issue.passed,
            closed: issue.closed
        });
    }
    
    /**
     * Vote - allows token holders to vote on issues
     */
    function vote(uint256 _issueId, Vote _vote) public {
        require(_issueId < issues.length, "Issue does not exist");
        
        Issue storage issue = issues[_issueId];
        
        // Check if voting is still open
        if (issue.closed) {
            revert VotingClosed();
        }
        
        // Check if voter has already voted on this issue
        if (issue.voters.contains(msg.sender)) {
            revert AlreadyVoted();
        }
        
        // Get voter's token balance
        uint256 voterWeight = balanceOf(msg.sender);
        
        // Check if voter holds tokens
        if (voterWeight == 0) {
            revert NoTokensHeld();
        }
        
        // Record the vote
        issue.voters.add(msg.sender);
        
        // Add votes based on the vote type
        if (_vote == Vote.FOR) {
            issue.votesFor += voterWeight;
        } else if (_vote == Vote.AGAINST) {
            issue.votesAgainst += voterWeight;
        } else if (_vote == Vote.ABSTAIN) {
            issue.votesAbstain += voterWeight;
        }
        
        issue.totalVotes += voterWeight;
        
        emit Voted(_issueId, msg.sender, _vote, voterWeight);
        
        // Check if quorum is reached
        if (issue.totalVotes >= issue.quorum) {
            issue.closed = true;
            
            // Check if issue passed (more FOR than AGAINST votes)
            if (issue.votesFor > issue.votesAgainst) {
                issue.passed = true;
            }
            
            emit IssueResolved(_issueId, issue.passed);
        }
    }
    
    /**
     * Check if an address has claimed tokens
     */
    function hasClaimedTokens(address _address) public view returns (bool) {
        return hasClaimed[_address];
    }
    
    /**
     * Get the number of issues created
     */
    function getIssueCount() public view returns (uint256) {
        return issues.length;
    }
    
    /**
     * Check if an address has voted on a specific issue
     */
    function hasVoted(uint256 _issueId, address _voter) public view returns (bool) {
        require(_issueId < issues.length, "Issue does not exist");
        return issues[_issueId].voters.contains(_voter);
    }
    
    /**
     * Get remaining tokens that can be claimed
     */
    function getRemainingClaimableTokens() public view returns (uint256) {
        if (totalSupply() >= maxSupply) {
            return 0;
        }
        return maxSupply - totalSupply();
    }
}