// SPDX-License-Identifier: LicenseRef-VPL WITH AGPL-3.0-only
pragma solidity 0.8.30;

/**
  @custom:benediction DEVS BENEDICAT ET PROTEGAT CONTRACTVM MEVM
  @title The Bomb
  @author Tim Clancy <tim-clancy.eth>
  @custom:terry "VC doesn’t help. Just wait. I might be in CIA prision. God has
    to kill CIA and FBI."

  Somebody set up us The Bomb. This is one man's attempt to create the worst
  block that will ever exist. I do this because I love Ethereum.

  @custom:date December 1st, 2025.
*/
contract Bomb {

  /// The Bomb's internal storage.
  mapping (uint256 => uint256) public deuterium;

  /**
    The yield of Castle Bravo was much higher than expected.
  */
  function castle () external {
    uint256 slots = 2637;

    // Populate as many slots as possible with dummy data.
    for (uint256 i = 0; i < slots; ++i) {
      deuterium[i] = i + 1;
    }

    // Read as many slots as possible.
    uint256 gasBuffer = 50_000;
    uint256 result = 0;
    uint256 index = 0;
    uint256 count = slots;
    while (count > 0 && gasleft() > gasBuffer) {
      uint256 i = index;
      while (i < slots && gasleft() > gasBuffer) {
        unchecked {
          result = (result + deuterium[i] * 67108879) << 4;
          i += 11;
          count -= 1;
        }
      }
      unchecked {
        index += 1;
      }
    }

    // Store the computed result somewhere new.
    unchecked {
      deuterium[block.number * block.timestamp] = result;
    }
  }

  /**
    Bravo, bravo! Encore!

    @param _inputSize the size in bytes of the `modexp` input. Abuse something
      more than the upcoming EIP-7823 limit while you can!
    @param _iterations the number of times to chain serial `modexp` operations.
  */
  function bravo (
    uint256 _inputSize,
    uint256 _iterations
  ) external {

    /*
       Prepare input for the modexp precompile:
       - the size in bytes of the base (32 bytes)
       - the size in bytes of the exponent (32 bytes)
       - the size in bytes of the modulo (32 bytes)
       - the base (inputSize bytes)
       - the exponent (inputSize bytes)
       - the modulo (inputSize bytes)
       Total: 96 + 3 * inputSize
    */
    bytes memory input = new bytes(96 + 3 * _inputSize);
    assembly {
      let ptr := add(input, 32)

      // Store lengths.
      mstore(ptr, _inputSize)
      mstore(add(ptr, 32), _inputSize)
      mstore(add(ptr, 64), _inputSize)

      // Fill base, exponent, and modulus with 0xFF (all bits set).
      // Base starts at ptr + 96.
      // Exponent starts at ptr + 96 + inputSize.
      // Modulus starts at ptr + 96 + 2 * inputSize.
      let dataStart := add(ptr, 96)
      let totalDataLen := mul(3, _inputSize)
      for { let i := 0 } lt(i, totalDataLen) { i := add(i, 32) } {
        mstore(
          add(dataStart, i),
          0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
        )
      }

      // Make modulus odd (required for modexp to work properly).
      // Set last byte of modulus to 0xFD instead of 0xFF.
      let modEnd := add(dataStart, sub(totalDataLen, 1))
      mstore8(modEnd, 0xFD)
    }

    // Perform serial modexp calls until all gas is exhausted.
    for (uint256 i = 0; i < _iterations; ++i) {
      assembly {
        let ptr := add(input, 32)
        let totalLen := add(96, mul(3, _inputSize))
        let offset := add(ptr, 96)
        let success := staticcall(gas(), 0x05, ptr, totalLen, offset, _inputSize)
      }
    }

    // Store the first 32 bytes of the final modexp result.
    uint256 result;
    assembly {
      result := mload(add(add(input, 32), 96))
    }
    deuterium[block.number * block.timestamp] = result;
  }
}
