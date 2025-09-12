// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title Blockiq
 * @dev A decentralized knowledge sharing and verification platform
 * @author Blockiq Team
 */
contract Blockiq {
    // Struct to represent a knowledge submission
    struct Knowledge {
        uint256 id;
        address contributor;
        string title;
        string content;
        uint256 timestamp;
        uint256 verificationScore;
        bool isVerified;
        uint256 rewardAmount;
    }
    
    // Struct to represent a verifier
    struct Verifier {
        address verifierAddress;
        uint256 reputation;
        uint256 totalVerifications;
        bool isActive;
    }
    
    // State variables
    address public owner;
    uint256 public totalKnowledge;
    uint256 public verificationThreshold;
    uint256 public baseReward;
    
    // Mappings
    mapping(uint256 => Knowledge) public knowledgeBase;
    mapping(address => Verifier) public verifiers;
    mapping(uint256 => mapping(address => bool)) public hasVerified;
    mapping(address => uint256[]) public userContributions;
    
    // Events
    event KnowledgeSubmitted(uint256 indexed id, address indexed contributor, string title);
    event KnowledgeVerified(uint256 indexed id, address indexed verifier, uint256 newScore);
    event RewardDistributed(uint256 indexed id, address indexed contributor, uint256 amount);
    event VerifierRegistered(address indexed verifier);
    
    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    modifier onlyActiveVerifier() {
        require(verifiers[msg.sender].isActive, "Only active verifiers can call this function");
        _;
    }
    
    modifier validKnowledgeId(uint256 _id) {
        require(_id > 0 && _id <= totalKnowledge, "Invalid knowledge ID");
        _;
    }
    
    constructor(uint256 _verificationThreshold, uint256 _baseReward) {
        owner = msg.sender;
        verificationThreshold = _verificationThreshold;
        baseReward = _baseReward;
        totalKnowledge = 0;
    }
    
    /**
     * @dev Core Function 1: Submit new knowledge to the platform
     * @param _title The title of the knowledge submission
     * @param _content The detailed content of the knowledge
     */
    function submitKnowledge(string memory _title, string memory _content) external {
        require(bytes(_title).length > 0, "Title cannot be empty");
        require(bytes(_content).length > 0, "Content cannot be empty");
        
        totalKnowledge++;
        
        Knowledge memory newKnowledge = Knowledge({
            id: totalKnowledge,
            contributor: msg.sender,
            title: _title,
            content: _content,
            timestamp: block.timestamp,
            verificationScore: 0,
            isVerified: false,
            rewardAmount: 0
        });
        
        knowledgeBase[totalKnowledge] = newKnowledge;
        userContributions[msg.sender].push(totalKnowledge);
        
        emit KnowledgeSubmitted(totalKnowledge, msg.sender, _title);
    }
    
    /**
     * @dev Core Function 2: Verify submitted knowledge
     * @param _knowledgeId The ID of the knowledge to verify
     * @param _isAccurate Boolean indicating if the knowledge is accurate
     */
    function verifyKnowledge(uint256 _knowledgeId, bool _isAccurate) 
        external 
        onlyActiveVerifier 
        validKnowledgeId(_knowledgeId) 
    {
        require(!hasVerified[_knowledgeId][msg.sender], "Already verified this knowledge");
        require(!knowledgeBase[_knowledgeId].isVerified, "Knowledge already verified");
        
        hasVerified[_knowledgeId][msg.sender] = true;
        verifiers[msg.sender].totalVerifications++;
        
        if (_isAccurate) {
            knowledgeBase[_knowledgeId].verificationScore++;
            
            // Check if verification threshold is met
            if (knowledgeBase[_knowledgeId].verificationScore >= verificationThreshold) {
                knowledgeBase[_knowledgeId].isVerified = true;
                _distributeReward(_knowledgeId);
            }
        }
        
        emit KnowledgeVerified(_knowledgeId, msg.sender, knowledgeBase[_knowledgeId].verificationScore);
    }
    
    /**
     * @dev Core Function 3: Register as a verifier on the platform
     */
    function registerAsVerifier() external {
        require(!verifiers[msg.sender].isActive, "Already registered as verifier");
        
        verifiers[msg.sender] = Verifier({
            verifierAddress: msg.sender,
            reputation: 100, // Starting reputation
            totalVerifications: 0,
            isActive: true
        });
        
        emit VerifierRegistered(msg.sender);
    }
    
    /**
     * @dev Internal function to distribute rewards for verified knowledge
     * @param _knowledgeId The ID of the verified knowledge
     */
    function _distributeReward(uint256 _knowledgeId) internal {
        Knowledge storage knowledge = knowledgeBase[_knowledgeId];
        uint256 rewardAmount = baseReward + (knowledge.verificationScore * 10 ether);
        
        knowledge.rewardAmount = rewardAmount;
        
        // In a real implementation, this would transfer tokens/ETH
        // For demonstration, we're just recording the reward amount
        
        emit RewardDistributed(_knowledgeId, knowledge.contributor, rewardAmount);
    }
    
    /**
     * @dev Get knowledge details by ID
     * @param _knowledgeId The ID of the knowledge to retrieve
     * @return Knowledge struct containing all details
     */
    function getKnowledge(uint256 _knowledgeId) 
        external 
        view 
        validKnowledgeId(_knowledgeId) 
        returns (Knowledge memory) 
    {
        return knowledgeBase[_knowledgeId];
    }
    
    /**
     * @dev Get user's contribution count
     * @param _user Address of the user
     * @return Number of contributions made by the user
     */
    function getUserContributionCount(address _user) external view returns (uint256) {
        return userContributions[_user].length;
    }
    
    /**
     * @dev Get verifier information
     * @param _verifier Address of the verifier
     * @return Verifier struct containing verifier details
     */
    function getVerifierInfo(address _verifier) external view returns (Verifier memory) {
        return verifiers[_verifier];
    }
    
    /**
     * @dev Update verification threshold (only owner)
     * @param _newThreshold New verification threshold
     */
    function updateVerificationThreshold(uint256 _newThreshold) external onlyOwner {
        require(_newThreshold > 0, "Threshold must be greater than 0");
        verificationThreshold = _newThreshold;
    }
    
    /**
     * @dev Update base reward (only owner)
     * @param _newBaseReward New base reward amount
     */
    function updateBaseReward(uint256 _newBaseReward) external onlyOwner {
        baseReward = _newBaseReward;
    }
}
