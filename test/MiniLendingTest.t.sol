// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Test, console} from "forge-std/Test.sol";
import {MiniLending} from "../src/MiniLending.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// RUN
// forge test --match-contract MiniLendingTest -vvv
contract MiniLendingTest is Test {
    MiniLending public miniLending;
    address constant WBTC = 0x8aC2901Dd8A1F17a1A4768A6bA4C3751e3995B2D;
    address constant USDT = 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e;

    address public owner = makeAddr("owner");
    address public alice = makeAddr("Alice");
    address public bob = makeAddr("Bob");

    function setUp() public {
        vm.createSelectFork("celo_mainnet");
        miniLending = new MiniLending(WBTC, USDT);

        deal(WBTC, alice, 1000 * 1e8);
        deal(USDT, owner, 1000 * 1e6);
        deal(USDT, alice, 1000 * 1e6);
        deal(USDT, bob, 1000 * 1e6);
    }

    // RUN
    // forge test --match-contract MiniLendingTest --match-test test_Lending -vvv
    function test_Lending() public {
        // console.log(IERC20(WBTC).balanceOf(alice));
        // console.log(IERC20(USDT).balanceOf(alice));

        vm.startPrank(alice);
        IERC20(USDT).approve(address(miniLending), 1e6);
        miniLending.lending(1e6);
        vm.stopPrank();

        console.log("[ALICE] totalSupplyShares", miniLending.totalSupplyShares());
        console.log("[ALICE] userSupplyShares", miniLending.userSupplyShares(alice));
        console.log("[ALICE] totalSupplyAssets", miniLending.totalSupplyAssets());

        // console.log("===================================================");
        // console.log("Distribute Reward");
        // console.log("===================================================");
        // vm.startPrank(owner);
        // IERC20(USDT).approve(address(miniLending), 1e6);
        // miniLending.distributeRewards(1e6);
        // vm.stopPrank();

        vm.startPrank(bob);
        IERC20(USDT).approve(address(miniLending), 1e6);
        miniLending.lending(1e6);
        vm.stopPrank();

        console.log("[BOB] totalSupplyShares", miniLending.totalSupplyShares());
        console.log("[BOB] userSupplyShares", miniLending.userSupplyShares(bob));
        console.log("[BOB] totalSupplyAssets", miniLending.totalSupplyAssets());

        console.log("===================================================");
        console.log("Withdraw Lending");
        console.log("===================================================");

        vm.startPrank(bob);
        console.log("Bob Balance Before", IERC20(USDT).balanceOf(bob)); // 999.000000
        miniLending.withdrawLending(5e5);
        console.log("Bob Balance After", IERC20(USDT).balanceOf(bob)); // 1000.000000
        vm.stopPrank();

        vm.startPrank(alice);
        console.log("Alice Balance Before", IERC20(USDT).balanceOf(alice)); // 999.000000
        miniLending.withdrawLending(1e6);
        console.log("Alice Balance After", IERC20(USDT).balanceOf(alice)); // 1001.000000
        vm.stopPrank();
    }

    // RUN
    // forge test --match-contract MiniLendingTest --match-test test_borrow -vvv
    function test_borrow() public {
        vm.startPrank(bob);
        IERC20(USDT).approve(address(miniLending), 1000e6);
        miniLending.lending(1000e6);
        vm.stopPrank();

        vm.startPrank(alice);
        console.log("Alice Balance Before", IERC20(USDT).balanceOf(alice));
        IERC20(WBTC).approve(address(miniLending), 1000e8);
        miniLending.supplyCollateral(1000e8);
        miniLending.borrow(100e6);
        console.log("Alice Balance After", IERC20(USDT).balanceOf(alice));
        vm.stopPrank();

        console.log("");

        console.log("Total Borrow before", miniLending.totalDebtAssets());
        vm.warp(block.timestamp + 365 days);
        miniLending.accrueInterest();
        console.log("Total Borrow after", miniLending.totalDebtAssets());
    }
}
