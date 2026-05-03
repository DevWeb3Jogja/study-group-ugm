// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Test, console} from "forge-std/Test.sol";
import {IChainlink} from "../src/interfaces/IChainlink.sol";

// RUN
// forge test --match-contract TestPricefeed -vvv
contract TestPricefeed is Test {
    address constant BTC_USD_PRICEFEED = 0x128fE88eaa22bFFb868Bb3A584A54C96eE24014b;

    address constant ETH_USD_PRICEFEED = 0x1FcD30A73D67639c1cD89ff5746E7585731c083B;

    function setUp() public {
        vm.createSelectFork("celo_mainnet");
    }

    // RUN
    // forge test --match-contract TestPricefeed --match-test testGetPrice_BTC -vvv
    function testGetPrice_BTC() public view {
        IChainlink chainlink = IChainlink(BTC_USD_PRICEFEED);
        (, int256 price,,,) = chainlink.latestRoundData();
        console.log("BTC: ", price);
    }

    // RUN
    // forge test --match-contract TestPricefeed --match-test testGetPrice_ETH -vvv
    function testGetPrice_ETH() public view {
        IChainlink chainlink = IChainlink(ETH_USD_PRICEFEED);
        (, int256 price,,,) = chainlink.latestRoundData();
        console.log("ETH: ", price);
    }

    // RUN
    // forge test --match-contract TestPricefeed --match-test testGetPrice_ETH_BTC -vvv
    function testGetPrice_ETH_BTC() public view {
        int256 priceEth = helperGetPrice(ETH_USD_PRICEFEED); // ETH/USD
        int256 priceBtc = helperGetPrice(BTC_USD_PRICEFEED); // BTC/USD

        int256 priceBtcEth = priceBtc * 1e18 / priceEth;

        console.log("ETH/USD: ", priceEth);
        console.log("BTC/USD: ", priceBtc);
        console.log("BTC/ETH: ", priceBtcEth);
    }

    function helperGetPrice(address _pricefeed) public view returns (int256 price) {
        IChainlink chainlink = IChainlink(_pricefeed);
        (, price,,,) = chainlink.latestRoundData();
    }
}
