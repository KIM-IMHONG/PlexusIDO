namespace PlexusIDO.Contracts.PlexusIDO.ContractDefinition

open System
open System.Threading.Tasks
open System.Collections.Generic
open System.Numerics
open Nethereum.Hex.HexTypes
open Nethereum.ABI.FunctionEncoding.Attributes

    type SeedUser() =
            [<Parameter("uint256", "seedUserClaimableAmount", 1)>]
            member val public SeedUserClaimableAmount = Unchecked.defaultof<BigInteger> with get, set
            [<Parameter("uint256", "seedUserTotalClaimed", 2)>]
            member val public SeedUserTotalClaimed = Unchecked.defaultof<BigInteger> with get, set
            [<Parameter("uint256", "seedUpdateLastClaimTimestamp", 3)>]
            member val public SeedUpdateLastClaimTimestamp = Unchecked.defaultof<BigInteger> with get, set
    

