// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// Keyword: Vault, Money Market, Lending Pool
contract MiniLending {
    address public collateral;
    address public debt;

    mapping(address => uint256) public userSupplyShares;
    mapping(address => uint256) public userDebtShares;

    mapping(address => uint256) public userCollateral;

    uint256 public totalSupplyShares;
    uint256 public totalSupplyAssets;
    uint256 public totalDebtShares;
    uint256 public totalDebtAssets;

    uint256 public constant interestRate = 0.05e18; // 5%

    uint256 public lastAccrued;

    error NoLiquidityAdded();
    error InsufficientLiquidity();

    constructor(address _collateral, address _debt) {
        collateral = _collateral;
        debt = _debt;
        lastAccrued = block.timestamp;
    }

    // CEI Patterns
    function lending(uint256 _amount) public {
        if (_amount == 0) revert NoLiquidityAdded();

        if (totalSupplyShares == 0) {
            userSupplyShares[msg.sender] = _amount;
            totalSupplyShares += _amount;
        } else {
            uint256 _shares = (_amount * totalSupplyShares) / totalSupplyAssets;
            userSupplyShares[msg.sender] += _shares;
            totalSupplyShares += _shares;
        }
        totalSupplyAssets += _amount;

        IERC20(debt).transferFrom(msg.sender, address(this), _amount);
    }

    function withdrawLending(uint256 _shares) public {
        if (_shares == 0) revert InsufficientLiquidity();
        if (userSupplyShares[msg.sender] < _shares) revert InsufficientLiquidity();

        uint256 _amount = (_shares * totalSupplyAssets) / totalSupplyShares;

        userSupplyShares[msg.sender] -= _shares;
        totalSupplyShares -= _shares;
        totalSupplyAssets -= _amount;

        IERC20(debt).transfer(msg.sender, _amount);
    }

    function supplyCollateral(uint256 _amount) public {
        if (_amount == 0) revert NoLiquidityAdded();
        userCollateral[msg.sender] += _amount;
        IERC20(collateral).transferFrom(msg.sender, address(this), _amount);
    }

    function withdrawCollateral(uint256 _amount) public {
        if (_amount == 0) revert NoLiquidityAdded();
        if (userCollateral[msg.sender] < _amount) revert InsufficientLiquidity();
        userCollateral[msg.sender] -= _amount;
        IERC20(collateral).transfer(msg.sender, _amount);
    }

    function borrow(uint256 _amount) public {
        if (_amount == 0) revert NoLiquidityAdded();
        if (userCollateral[msg.sender] < _amount) revert InsufficientLiquidity();

        uint256 _debtShares = (_amount * totalSupplyShares) / totalSupplyAssets;
        userDebtShares[msg.sender] += _debtShares;
        totalDebtShares += _debtShares;
        totalDebtAssets += _amount;

        IERC20(debt).transfer(msg.sender, _amount);
    }

    function repay(uint256 _amount) public {
        if (_amount == 0) revert NoLiquidityAdded();
        if (userDebtShares[msg.sender] < _amount) revert InsufficientLiquidity();

        uint256 _debtShares = (_amount * totalSupplyShares) / totalSupplyAssets;
        userDebtShares[msg.sender] -= _debtShares;
        totalDebtShares -= _debtShares;
        totalDebtAssets -= _amount;

        IERC20(debt).transferFrom(msg.sender, address(this), _amount);
    }

    // function distributeRewards(uint256 _amount) public {
    //     totalSupplyAssets += _amount;
    //     IERC20(debt).transferFrom(msg.sender, address(this), _amount);
    // }

    function accrueInterest() public {
        _accrueInterest();
    }

    function _accrueInterest() internal {
        uint256 interestPerYear = totalDebtAssets * interestRate / 1e18;

        uint256 elapsedTime = block.timestamp - lastAccrued;
        uint256 totalInterest = interestPerYear * elapsedTime / 365 days;

        totalDebtAssets += totalInterest;
        totalSupplyAssets += totalInterest;
        lastAccrued = block.timestamp;
    }
}
