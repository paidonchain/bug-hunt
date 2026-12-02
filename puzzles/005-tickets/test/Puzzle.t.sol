// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {TicketSale} from "../src/TicketSale.sol";
import {TicketSaleFixed} from "../src/TicketSaleFixed.sol";
interface Vm { function prank(address) external; function prank(address, address) external; function deal(address, uint256) external; function addr(uint256) external returns (address); function sign(uint256, bytes32) external returns (uint8, bytes32, bytes32); function expectRevert() external; }
Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
interface IS { function buy(address[] calldata) external payable; function tickets(address) external view returns (uint256); }
contract Puzzle005Test {
    function _deploy(bool f) internal returns (IS s) { s = f ? IS(address(new TicketSaleFixed())) : IS(address(new TicketSale())); }
    function _exploit(IS s) internal returns (uint256 got) { address[] memory r = new address[](10); for (uint i; i < 10; i++) r[i] = address(0xBAD); s.buy{value: 1 ether}(r); got = s.tickets(address(0xBAD)); }
    function test_exploitWorksOnVulnerable() public { require(_exploit(_deploy(false)) == 10, "10 tickets for the price of 1"); }
    function test_exploitFailsOnFixed() public { IS s = _deploy(true); try this.exploitExt(s) {} catch {} require(s.tickets(address(0xBAD)) == 0, "no free tickets"); }
    function exploitExt(IS s) external { _exploit(s); }
    function _normal(IS s) internal { address[] memory r = new address[](2); r[0] = address(0xB0B); r[1] = address(0xCA7); s.buy{value: 2 ether}(r); require(s.tickets(address(0xB0B)) == 1 && s.tickets(address(0xCA7)) == 1, "ok"); }
    function test_normalUseVulnerable() public { _normal(_deploy(false)); }
    function test_normalUseFixed() public { _normal(_deploy(true)); }
}
