namespace PlexusIDO.Contracts.PlexusIDO.ContractDefinition

open System
open System.Threading.Tasks
open System.Collections.Generic
open System.Numerics
open Nethereum.Hex.HexTypes
open Nethereum.ABI.FunctionEncoding.Attributes

    type PrivateUser() =
            [<Parameter("uint256", "privateUserClaimableAmount", 1)>]
            member val public PrivateUserClaimableAmount = Unchecked.defaultof<BigInteger> with get, set
            [<Parameter("uint256", "privateUpdateLastClaimTimestamp", 2)>]
            member val public PrivateUpdateLastClaimTimestamp = Unchecked.defaultof<BigInteger> with get, set
            [<Parameter("uint256", "privateUserTotalClaimed", 3)>]
            member val public PrivateUserTotalClaimed = Unchecked.defaultof<BigInteger> with get, set
    

