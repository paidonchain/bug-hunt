// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {Points} from "../src/Points.sol";
import {PointsFixed} from "../src/PointsFixed.sol";
interface Vm { function prank(address) external; function deal(address, uint256) external; }
Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
interface IP { function buy() external payable; function move(address, uint256) external; function redeem(uint256) external; function balanceOf(address) external view returns (uint256); }
contract Puzzle009Test {
    address thief = address(0xBAD);
    function _deploy(bool f) internal returns (IP p) { p = f ? IP(address(new PointsFixed())) : IP(address(new Points())); p.buy{value: 10 ether}(); }
    function _exploit(IP p) internal { vm.deal(thief, 1 ether); vm.prank(thief); p.buy{value: 1 ether}(); for (uint i; i < 4; i++) { uint256 b = p.balanceOf(thief); vm.prank(thief); p.move(thief, b); } uint256 bal = p.balanceOf(thief); if (bal > address(p).balance) bal = address(p).balance; vm.prank(thief); p.redeem(bal); }
    function test_exploitWorksOnVulnerable() public { IP p = _deploy(false); _exploit(p); require(thief.balance > 1 ether, "printed points and redeemed them"); }
    function test_exploitFailsOnFixed() public { IP p = _deploy(true); try this.exploitExt(p) {} catch {} require(thief.balance <= 1 ether && address(p).balance >= 10 ether, "safe"); }
    function exploitExt(IP p) external { _exploit(p); }
    function _normal(IP p) internal { address u = address(0xB0B); address w = address(0xCA7); vm.deal(u, 3 ether); vm.prank(u); p.buy{value: 3 ether}(); vm.prank(u); p.move(w, 1 ether); require(p.balanceOf(u) == 2 ether && p.balanceOf(w) == 1 ether, "moved"); vm.prank(w); p.redeem(1 ether); require(w.balance == 1 ether, "redeemed"); }
    function test_normalUseVulnerable() public { _normal(_deploy(false)); }
    function test_normalUseFixed() public { _normal(_deploy(true)); }
}
