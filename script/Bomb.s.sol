// SPDX-License-Identifier: LicenseRef-VPL WITH AGPL-3.0-only
pragma solidity 0.8.30;

import {
  Script, console
} from "forge-std/Script.sol";

import {
  Bomb
} from "../src/Bomb.sol";

/**
  This is a stripped-down CreateX interface for using CREATE3 to perform
  contract deployment at a predetermined address. Thank you, CreateX.
*/
interface ICreateX {

  /**
    Use the CREATE3 technique to deploy a contract at a predetermined address.

    @param _salt The salt used to determine the contract address.
    @param _initCode The contract creation bytecode.

    @return _ The address of the newly-deployed contract.
  */
  function deployCreate3 (
    bytes32 _salt,
    bytes memory _initCode
  ) external payable returns (address);
}

contract Deploy is Script {

  /// This error is emitted if an expected deployment address is incorrect.
  error UnexpectedAddress ();

  function run () external {

    // Retrieve our configuration details.
    uint256 DEPLOYER_PRIVATE_KEY = vm.envUint("PRIVATE_KEY");
    address DEPLOYER = vm.addr(DEPLOYER_PRIVATE_KEY);
    address CREATEX = 0xba5Ed099633D3B313e4D5F7bdc1305d3c28ba5Ed;
    address EXPECTED_BOMB_ADDRESS = 0x0000000000004FF483651151c796B2E851cd586e;
    bytes32 BOMB_SALT = 0x7ade446bad517a0120b6fe000000000000000000000000000000000000000000;

    console.log("Environment ...");
    console.log("  - DEPLOYER: %s", DEPLOYER);
    console.log("  - CREATEX: %s", CREATEX);
    console.log("  - EXPECTED_BOMB_ADDRESS: %s", EXPECTED_BOMB_ADDRESS);
    console.log("  - BOMB_SALT:");
    console.logBytes32(BOMB_SALT);
    console.log("--------------------------------");

    // Begin deploying; deploy the atomic deployer.
    console.log("Runtime ...");
    vm.startBroadcast(DEPLOYER_PRIVATE_KEY);

    // Set up us The Bomb.
    address bombAddress = ICreateX(CREATEX).deployCreate3(
      BOMB_SALT,
      abi.encodePacked(
        type(Bomb).creationCode,
        abi.encode(
          EXPECTED_BOMB_ADDRESS
        )
      )
    );
    console.log("  - Bomb: %s", bombAddress);
    if (bombAddress != EXPECTED_BOMB_ADDRESS) {
      revert UnexpectedAddress();
    }
    vm.stopBroadcast();
  }
}


