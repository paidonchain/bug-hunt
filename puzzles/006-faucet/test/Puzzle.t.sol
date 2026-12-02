// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {Faucet} from "../src/Faucet.sol";
import {FaucetFixed} from "../src/FaucetFixed.sol";
interface Vm { function prank(address) external; function prank(address, address) external; function deal(address, uint256) external; function addr(uint256) external returns (address); function sign(uint256, bytes32) external returns (uint8, bytes32, bytes32); }
Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
interface IF { function claimHash(address, uint256) external view returns (bytes32); function claim(uint256, uint8, bytes32, bytes32) external; }
contract Puzzle006Test {
    uint256 pk = 0x5151; address user = address(0xBAD);
    function _deploy(bool f) internal returns (IF x) { address s = vm.addr(pk); x = f ? IF(address(new FaucetFixed(s))) : IF(address(new Faucet(s))); vm.deal(address(x), 10 ether); }
    function _claim(IF x, bytes32 h) internal { (uint8 v, bytes32 r, bytes32 s) = vm.sign(pk, h); vm.prank(user); x.claim(1 ether, v, r, s); }
    // the user legitimately claims on faucet A, then replays A's signature on faucet B
    function _exploit(bool f) internal returns (uint256) { IF a = _deploy(f); IF b = _deploy(f); bytes32 h = a.claimHash(user, 1 ether); _claim(a, h); try this.claimExt(b, h) {} catch {} return user.balance; }
    function claimExt(IF x, bytes32 h) external { _claim(x, h); }
    function test_exploitWorksOnVulnerable() public { require(_exploit(false) == 2 ether, "replayed on a second faucet"); }
    function test_exploitFailsOnFixed() public { require(_exploit(true) == 1 ether, "replay rejected"); }
    function _normal(bool f) internal { IF x = _deploy(f); _claim(x, x.claimHash(user, 1 ether)); require(user.balance == 1 ether, "ok"); }
    function test_normalUseVulnerable() public { _normal(false); }
    function test_normalUseFixed() public { _normal(true); }
}
