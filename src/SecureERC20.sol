// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title SecureERC20
 * @notice ERC-20 avec règles de sécurité simples :
 *         - 1 transfert par jour
 *         - montant maximum
 *         - blacklist
 */
contract SecureERC20 {

    
    string public name = "Secure Token";
    string public symbol = "SECT";
    uint8 public decimals = 18;

    
    uint256 private _totalSupply;
    mapping(address => uint256) private balances;
    mapping(address => mapping(address => uint256)) private allowances;

    
    mapping(address => uint256) public lastTransferTime;
    mapping(address => bool) public blacklisted;
    uint256 public maxTransferAmount;

    
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    
    constructor(uint256 initialSupply, uint256 maxAmount) {
        _totalSupply = initialSupply;
        balances[msg.sender] = initialSupply;
        maxTransferAmount = maxAmount;

        emit Transfer(address(0), msg.sender, initialSupply);
    }

    

    function totalSupply() external view returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) external view returns (uint256) {
        return balances[account];
    }

    function allowance(address owner, address spender) external view returns (uint256) {
        return allowances[owner][spender];
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    

    function transfer(address to, uint256 amount) external returns (bool) {
        require(!blacklisted[msg.sender], "Sender blacklisted");
        require(!blacklisted[to], "Receiver blacklisted");
        require(amount <= maxTransferAmount, "Amount exceeds limit");
        require(
            block.timestamp >= lastTransferTime[msg.sender] + 1 days,
            "Only one transfer per day"
        );
        require(balances[msg.sender] >= amount, "Insufficient balance");

        balances[msg.sender] -= amount;
        balances[to] += amount;
        lastTransferTime[msg.sender] = block.timestamp;

        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(!blacklisted[from], "Sender blacklisted");
        require(!blacklisted[to], "Receiver blacklisted");
        require(amount <= maxTransferAmount, "Amount exceeds limit");
        require(
            block.timestamp >= lastTransferTime[from] + 1 days,
            "Only one transfer per day"
        );
        require(balances[from] >= amount, "Insufficient balance");
        require(allowances[from][msg.sender] >= amount, "Allowance exceeded");

        allowances[from][msg.sender] -= amount;
        balances[from] -= amount;
        balances[to] += amount;
        lastTransferTime[from] = block.timestamp;

        emit Transfer(from, to, amount);
        return true;
    }
}

