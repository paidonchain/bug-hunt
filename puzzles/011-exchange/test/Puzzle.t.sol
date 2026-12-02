// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {Exchange} from "../src/Exchange.sol";
import {ExchangeFixed} from "../src/ExchangeFixed.sol";
interface Vm { function prank(address) external; function deal(address, uint256) external; }
Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
interface IE { function swap() external payable returns (uint256); function feesCollected() external view returns (uint256); }
contract Puzzle011Test {
    function _deploy(bool f) internal returns (IE e) { e = f ? IE(address(new ExchangeFixed())) : IE(address(new Exchange())); }
    // split a trade into 100 swaps of 9,999 wei each
    function _exploit(IE e) internal returns (uint256) { for (uint i; i < 100; i++) e.swap{value: 9_999}(); return e.feesCollected(); }
    function test_exploitWorksOnVulnerable() public { require(_exploit(_deploy(false)) == 0, "zero fees paid"); }
    function test_exploitFailsOnFixed() public { require(_exploit(_deploy(true)) > 0, "fees still charged"); }
    function _normal(IE e) internal { e.swap{value: 1 ether}(); require(e.feesCollected() == 0.003 ether, "0.30% fee"); }
    function test_normalUseVulnerable() public { _normal(_deploy(false)); }
    function test_normalUseFixed() public { _normal(_deploy(true)); }
    receive() external payable {}
}
