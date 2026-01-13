namespace PlexusIDO.Contracts.PlexusIDO.ContractDefinition

open System
open System.Threading.Tasks
open System.Collections.Generic
open System.Numerics
open Nethereum.Hex.HexTypes
open Nethereum.ABI.FunctionEncoding.Attributes

    type KolsUser() =
            [<Parameter("uint256", "kolsUserClaimableAmount", 1)>]
            member val public KolsUserClaimableAmount = Unchecked.defaultof<BigInteger> with get, set
            [<Parameter("uint256", "kolsUpdateLastClaimTimestamp", 2)>]
            member val public KolsUpdateLastClaimTimestamp = Unchecked.defaultof<BigInteger> with get, set
            [<Parameter("uint256", "kolsUserTotalClaimed", 3)>]
            member val public KolsUserTotalClaimed = Unchecked.defaultof<BigInteger> with get, set
    

