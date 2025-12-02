// SPDX-License-Identifier: LicenseRef-VPL WITH AGPL-3.0-only
pragma solidity 0.8.30;

import "forge-std/Test.sol";
import "../src/Bomb.sol";

/**
  @custom:benediction DEVS BENEDICAT ET PROTEGAT CONTRACTVM MEVM
  @title The Bomb
  @author Tim Clancy <tim-clancy.eth>
  @custom:terry "VC doesn’t help. Just wait. I might be in CIA prision. God has
    to kill CIA and FBI."

  Performing tests of The Bomb.

  @custom:date December 1st, 2025.
*/
contract BombTest is Test {

  /// The Bomb.
  Bomb public bomb;

  /// Set up us The Bomb.
  function setUp () public {
    bomb = new Bomb();
  }

  /**
    Test function castle. 
  */
  function test_castle () public {
    uint256 gasLimit = 60_000_000;
    uint256 gasBefore = gasleft();

    bomb.castle{ gas: gasLimit }();

    uint256 gasAfter = gasleft();
    uint256 gasUsed = gasBefore - gasAfter;
    emit log_named_uint("gas limit", gasLimit);
    emit log_named_uint("gas used", gasUsed);
    emit log_named_uint("gas left", gasAfter);

    // Should use at least 99% of the gas.
    assertGt(gasUsed, (gasLimit * 99) / 100, "should destroy block");
  }

  /**
    Test function bravo with one large modexp call.
  */
  function test_bravo_oneshot () public {
    uint256 gasLimit = 60_000_000;
    uint256 gasBefore = gasleft();

    bomb.bravo{ gas: gasLimit }(1120, 1);

    uint256 gasAfter = gasleft();
    uint256 gasUsed = gasBefore - gasAfter;
    emit log_named_uint("gas limit", gasLimit);
    emit log_named_uint("gas used", gasUsed);
    emit log_named_uint("gas left", gasAfter);

    // Should use at least 95% of the gas.
    assertGt(gasUsed, (gasLimit * 95) / 100, "should destroy block");
  }

  /**
    Test function bravo with many serial modexp calls.
  */
  function test_bravo_serial () public {
    uint256 gasLimit = 60_000_000;
    uint256 gasBefore = gasleft();

    bomb.bravo{ gas: gasLimit }(32, (37888));

    uint256 gasAfter = gasleft();
    uint256 gasUsed = gasBefore - gasAfter;
    emit log_named_uint("gas limit", gasLimit);
    emit log_named_uint("gas used", gasUsed);
    emit log_named_uint("gas left", gasAfter);

    // Should use at least 99% of the gas.
    assertGt(gasUsed, (gasLimit * 99) / 100, "should destroy block");
  }
}
