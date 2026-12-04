// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {Payroll} from "../src/Payroll.sol";
import {PayrollFixed} from "../src/PayrollFixed.sol";
interface Vm { function prank(address) external; function deal(address, uint256) external; }
Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
interface IP { function credit(address) external payable; function withdraw() external; function owed(address) external view returns (uint256); }
contract SmartWallet { uint256 public received; function pull(IP p) external { p.withdraw(); } receive() external payable { received += msg.value; } } // >2300 gas receive
contract Puzzle013Test {
    function _deploy(bool f) internal returns (IP p) { p = f ? IP(address(new PayrollFixed())) : IP(address(new Payroll())); }
    function _exploit(IP p) internal returns (SmartWallet w) { w = new SmartWallet(); p.credit{value: 5 ether}(address(w)); try w.pull(p) {} catch {} }
    function test_exploitWorksOnVulnerable() public { IP p = _deploy(false); SmartWallet w = _exploit(p); require(p.owed(address(w)) == 0 && address(w).balance == 0, "salary silently lost"); }
    function test_exploitFailsOnFixed() public { IP p = _deploy(true); SmartWallet w = _exploit(p); require(address(w).balance == 5 ether && p.owed(address(w)) == 0, "smart wallet actually paid"); }
    function _normal(IP p) internal { address e = address(0xB0B); p.credit{value: 2 ether}(e); vm.prank(e); p.withdraw(); require(e.balance == 2 ether, "paid"); }
    function test_normalUseVulnerable() public { _normal(_deploy(false)); }
    function test_normalUseFixed() public { _normal(_deploy(true)); }
}
