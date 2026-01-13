namespace PlexusIDO.Contracts.PlexusIDO

open System
open System.Threading.Tasks
open System.Collections.Generic
open System.Numerics
open Nethereum.Hex.HexTypes
open Nethereum.ABI.FunctionEncoding.Attributes
open Nethereum.Web3
open Nethereum.RPC.Eth.DTOs
open Nethereum.Contracts.CQS
open Nethereum.Contracts.ContractHandlers
open Nethereum.Contracts
open System.Threading
open PlexusIDO.Contracts.PlexusIDO.ContractDefinition


    type PlexusIDOService (web3: Web3, contractAddress: string) =
    
        member val Web3 = web3 with get
        member val ContractHandler = web3.Eth.GetContractHandler(contractAddress) with get
    
        static member DeployContractAndWaitForReceiptAsync(web3: Web3, plexusIDODeployment: PlexusIDODeployment, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> = 
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            web3.Eth.GetContractDeploymentHandler<PlexusIDODeployment>().SendRequestAndWaitForReceiptAsync(plexusIDODeployment, cancellationTokenSourceVal)
        
        static member DeployContractAsync(web3: Web3, plexusIDODeployment: PlexusIDODeployment): Task<string> =
            web3.Eth.GetContractDeploymentHandler<PlexusIDODeployment>().SendRequestAsync(plexusIDODeployment)
        
        static member DeployContractAndGetServiceAsync(web3: Web3, plexusIDODeployment: PlexusIDODeployment, ?cancellationTokenSource : CancellationTokenSource) = async {
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            let! receipt = PlexusIDOService.DeployContractAndWaitForReceiptAsync(web3, plexusIDODeployment, cancellationTokenSourceVal) |> Async.AwaitTask
            return new PlexusIDOService(web3, receipt.ContractAddress);
            }
    
        member this.AdvisorTotalSupplyQueryAsync(advisorTotalSupplyFunction: AdvisorTotalSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AdvisorTotalSupplyFunction, BigInteger>(advisorTotalSupplyFunction, blockParameterVal)
            
        member this.AirdropImmeSupplyQueryAsync(airdropImmeSupplyFunction: AirdropImmeSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AirdropImmeSupplyFunction, BigInteger>(airdropImmeSupplyFunction, blockParameterVal)
            
        member this.AirdropTotalSupplyQueryAsync(airdropTotalSupplyFunction: AirdropTotalSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AirdropTotalSupplyFunction, BigInteger>(airdropTotalSupplyFunction, blockParameterVal)
            
        member this.ContributorStandardSupplyQueryAsync(contributorStandardSupplyFunction: ContributorStandardSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<ContributorStandardSupplyFunction, BigInteger>(contributorStandardSupplyFunction, blockParameterVal)
            
        member this.EcosystemTotalSupplyQueryAsync(ecosystemTotalSupplyFunction: EcosystemTotalSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<EcosystemTotalSupplyFunction, BigInteger>(ecosystemTotalSupplyFunction, blockParameterVal)
            
        member this.KolsTotalSupplyQueryAsync(kolsTotalSupplyFunction: KolsTotalSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<KolsTotalSupplyFunction, BigInteger>(kolsTotalSupplyFunction, blockParameterVal)
            
        member this.LiquidityClaimAmountQueryAsync(liquidityClaimAmountFunction: LiquidityClaimAmountFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<LiquidityClaimAmountFunction, BigInteger>(liquidityClaimAmountFunction, blockParameterVal)
            
        member this.MarketingTotalSupplyQueryAsync(marketingTotalSupplyFunction: MarketingTotalSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<MarketingTotalSupplyFunction, BigInteger>(marketingTotalSupplyFunction, blockParameterVal)
            
        member this.PlxAccPrecisionQueryAsync(plxAccPrecisionFunction: PlxAccPrecisionFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<PlxAccPrecisionFunction, BigInteger>(plxAccPrecisionFunction, blockParameterVal)
            
        member this.PrivateTotalSupplyQueryAsync(privateTotalSupplyFunction: PrivateTotalSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<PrivateTotalSupplyFunction, BigInteger>(privateTotalSupplyFunction, blockParameterVal)
            
        member this.SeedTotalSupplyQueryAsync(seedTotalSupplyFunction: SeedTotalSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<SeedTotalSupplyFunction, BigInteger>(seedTotalSupplyFunction, blockParameterVal)
            
        member this.TeamTotalSupplyQueryAsync(teamTotalSupplyFunction: TeamTotalSupplyFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<TeamTotalSupplyFunction, BigInteger>(teamTotalSupplyFunction, blockParameterVal)
            
        member this.TGETimestampQueryAsync(tGETimestampFunction: TGETimestampFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<TGETimestampFunction, BigInteger>(tGETimestampFunction, blockParameterVal)
            
        member this.CalculmonthQueryAsync(calculmonthFunction: CalculmonthFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<CalculmonthFunction, BigInteger>(calculmonthFunction, blockParameterVal)
            
        member this.MulPrecisionQueryAsync(mulPrecisionFunction: MulPrecisionFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<MulPrecisionFunction, BigInteger>(mulPrecisionFunction, blockParameterVal)
            
        member this.AdvisorClaimPlxRequestAsync(advisorClaimPlxFunction: AdvisorClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(advisorClaimPlxFunction);
        
        member this.AdvisorClaimPlxRequestAndWaitForReceiptAsync(advisorClaimPlxFunction: AdvisorClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(advisorClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.AdvisorReleaseTimeQueryAsync(advisorReleaseTimeFunction: AdvisorReleaseTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AdvisorReleaseTimeFunction, BigInteger>(advisorReleaseTimeFunction, blockParameterVal)
            
        member this.AdvisorTotalClaimedQueryAsync(advisorTotalClaimedFunction: AdvisorTotalClaimedFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AdvisorTotalClaimedFunction, BigInteger>(advisorTotalClaimedFunction, blockParameterVal)
            
        member this.AdvisorUpdateLastClaimTimeQueryAsync(advisorUpdateLastClaimTimeFunction: AdvisorUpdateLastClaimTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AdvisorUpdateLastClaimTimeFunction, BigInteger>(advisorUpdateLastClaimTimeFunction, blockParameterVal)
            
        member this.AirdropTotalClaimableQueryAsync(airdropTotalClaimableFunction: AirdropTotalClaimableFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AirdropTotalClaimableFunction, BigInteger>(airdropTotalClaimableFunction, blockParameterVal)
            
        member this.AirdropTotalClaimableAmountQueryAsync(airdropTotalClaimableAmountFunction: AirdropTotalClaimableAmountFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AirdropTotalClaimableAmountFunction, BigInteger>(airdropTotalClaimableAmountFunction, blockParameterVal)
            
        member this.AirdropTotalClaimedQueryAsync(airdropTotalClaimedFunction: AirdropTotalClaimedFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AirdropTotalClaimedFunction, BigInteger>(airdropTotalClaimedFunction, blockParameterVal)
            
        member this.AirdropUpdateLastClaimTimeQueryAsync(airdropUpdateLastClaimTimeFunction: AirdropUpdateLastClaimTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<AirdropUpdateLastClaimTimeFunction, BigInteger>(airdropUpdateLastClaimTimeFunction, blockParameterVal)
            
        member this.AirdropUserClaimPlxRequestAsync(airdropUserClaimPlxFunction: AirdropUserClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(airdropUserClaimPlxFunction);
        
        member this.AirdropUserClaimPlxRequestAndWaitForReceiptAsync(airdropUserClaimPlxFunction: AirdropUserClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(airdropUserClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.CallPlxBalanceQueryAsync(callPlxBalanceFunction: CallPlxBalanceFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<CallPlxBalanceFunction, BigInteger>(callPlxBalanceFunction, blockParameterVal)
            
        member this.CheckKolsStructQueryAsync(checkKolsStructFunction: CheckKolsStructFunction, ?blockParameter: BlockParameter): Task<CheckKolsStructOutputDTO> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryDeserializingToObjectAsync<CheckKolsStructFunction, CheckKolsStructOutputDTO>(checkKolsStructFunction, blockParameterVal)
            
        member this.CheckPrivateStructQueryAsync(checkPrivateStructFunction: CheckPrivateStructFunction, ?blockParameter: BlockParameter): Task<CheckPrivateStructOutputDTO> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryDeserializingToObjectAsync<CheckPrivateStructFunction, CheckPrivateStructOutputDTO>(checkPrivateStructFunction, blockParameterVal)
            
        member this.CheckSeedStructQueryAsync(checkSeedStructFunction: CheckSeedStructFunction, ?blockParameter: BlockParameter): Task<CheckSeedStructOutputDTO> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryDeserializingToObjectAsync<CheckSeedStructFunction, CheckSeedStructOutputDTO>(checkSeedStructFunction, blockParameterVal)
            
        member this.ContributorClaimPlxRequestAsync(contributorClaimPlxFunction: ContributorClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(contributorClaimPlxFunction);
        
        member this.ContributorClaimPlxRequestAndWaitForReceiptAsync(contributorClaimPlxFunction: ContributorClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(contributorClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.ContributorTotalClaimedQueryAsync(contributorTotalClaimedFunction: ContributorTotalClaimedFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<ContributorTotalClaimedFunction, BigInteger>(contributorTotalClaimedFunction, blockParameterVal)
            
        member this.ContributorUpdateLastClaimTimeQueryAsync(contributorUpdateLastClaimTimeFunction: ContributorUpdateLastClaimTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<ContributorUpdateLastClaimTimeFunction, BigInteger>(contributorUpdateLastClaimTimeFunction, blockParameterVal)
            
        member this.EcosystemClaimPlxRequestAsync(ecosystemClaimPlxFunction: EcosystemClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(ecosystemClaimPlxFunction);
        
        member this.EcosystemClaimPlxRequestAndWaitForReceiptAsync(ecosystemClaimPlxFunction: EcosystemClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(ecosystemClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.EcosystemTotalClaimedQueryAsync(ecosystemTotalClaimedFunction: EcosystemTotalClaimedFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<EcosystemTotalClaimedFunction, BigInteger>(ecosystemTotalClaimedFunction, blockParameterVal)
            
        member this.EcosystemUpdateLastClaimTimeQueryAsync(ecosystemUpdateLastClaimTimeFunction: EcosystemUpdateLastClaimTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<EcosystemUpdateLastClaimTimeFunction, BigInteger>(ecosystemUpdateLastClaimTimeFunction, blockParameterVal)
            
        member this.EmergencyWithdrawRequestAsync(emergencyWithdrawFunction: EmergencyWithdrawFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(emergencyWithdrawFunction);
        
        member this.EmergencyWithdrawRequestAndWaitForReceiptAsync(emergencyWithdrawFunction: EmergencyWithdrawFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(emergencyWithdrawFunction, cancellationTokenSourceVal);
        
        member this.GasTransferRequestAsync(gasTransferFunction: GasTransferFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(gasTransferFunction);
        
        member this.GasTransferRequestAndWaitForReceiptAsync(gasTransferFunction: GasTransferFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(gasTransferFunction, cancellationTokenSourceVal);
        
        member this.InitRequestAsync(initFunction: InitFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(initFunction);
        
        member this.InitRequestAndWaitForReceiptAsync(initFunction: InitFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(initFunction, cancellationTokenSourceVal);
        
        member this.KolsClaimPlxRequestAsync(kolsClaimPlxFunction: KolsClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(kolsClaimPlxFunction);
        
        member this.KolsClaimPlxRequestAndWaitForReceiptAsync(kolsClaimPlxFunction: KolsClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(kolsClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.KolsTotalClaimableAmountQueryAsync(kolsTotalClaimableAmountFunction: KolsTotalClaimableAmountFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<KolsTotalClaimableAmountFunction, BigInteger>(kolsTotalClaimableAmountFunction, blockParameterVal)
            
        member this.LiquidityClaimCountQueryAsync(liquidityClaimCountFunction: LiquidityClaimCountFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<LiquidityClaimCountFunction, BigInteger>(liquidityClaimCountFunction, blockParameterVal)
            
        member this.LiquidityClaimPlxRequestAsync(liquidityClaimPlxFunction: LiquidityClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(liquidityClaimPlxFunction);
        
        member this.LiquidityClaimPlxRequestAndWaitForReceiptAsync(liquidityClaimPlxFunction: LiquidityClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(liquidityClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.LiquiditySecondReleaseTimeQueryAsync(liquiditySecondReleaseTimeFunction: LiquiditySecondReleaseTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<LiquiditySecondReleaseTimeFunction, BigInteger>(liquiditySecondReleaseTimeFunction, blockParameterVal)
            
        member this.LiquidityTotalClaimedQueryAsync(liquidityTotalClaimedFunction: LiquidityTotalClaimedFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<LiquidityTotalClaimedFunction, BigInteger>(liquidityTotalClaimedFunction, blockParameterVal)
            
        member this.MarketingClaimPlxRequestAsync(marketingClaimPlxFunction: MarketingClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(marketingClaimPlxFunction);
        
        member this.MarketingClaimPlxRequestAndWaitForReceiptAsync(marketingClaimPlxFunction: MarketingClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(marketingClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.MarketingTotalClaimedQueryAsync(marketingTotalClaimedFunction: MarketingTotalClaimedFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<MarketingTotalClaimedFunction, BigInteger>(marketingTotalClaimedFunction, blockParameterVal)
            
        member this.MarketingUpdateLastClaimTimeQueryAsync(marketingUpdateLastClaimTimeFunction: MarketingUpdateLastClaimTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<MarketingUpdateLastClaimTimeFunction, BigInteger>(marketingUpdateLastClaimTimeFunction, blockParameterVal)
            
        member this.OwnerQueryAsync(ownerFunction: OwnerFunction, ?blockParameter: BlockParameter): Task<string> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<OwnerFunction, string>(ownerFunction, blockParameterVal)
            
        member this.OwnerDistributeAirdropUserPlxRequestAsync(ownerDistributeAirdropUserPlxFunction: OwnerDistributeAirdropUserPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(ownerDistributeAirdropUserPlxFunction);
        
        member this.OwnerDistributeAirdropUserPlxRequestAndWaitForReceiptAsync(ownerDistributeAirdropUserPlxFunction: OwnerDistributeAirdropUserPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(ownerDistributeAirdropUserPlxFunction, cancellationTokenSourceVal);
        
        member this.OwnerDistributeAirdropUserPlxSingleRequestAsync(ownerDistributeAirdropUserPlxSingleFunction: OwnerDistributeAirdropUserPlxSingleFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(ownerDistributeAirdropUserPlxSingleFunction);
        
        member this.OwnerDistributeAirdropUserPlxSingleRequestAndWaitForReceiptAsync(ownerDistributeAirdropUserPlxSingleFunction: OwnerDistributeAirdropUserPlxSingleFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(ownerDistributeAirdropUserPlxSingleFunction, cancellationTokenSourceVal);
        
        member this.PauseOnOffRequestAsync(pauseOnOffFunction: PauseOnOffFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(pauseOnOffFunction);
        
        member this.PauseOnOffRequestAndWaitForReceiptAsync(pauseOnOffFunction: PauseOnOffFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(pauseOnOffFunction, cancellationTokenSourceVal);
        
        member this.PausedQueryAsync(pausedFunction: PausedFunction, ?blockParameter: BlockParameter): Task<bool> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<PausedFunction, bool>(pausedFunction, blockParameterVal)
            
        member this.PlexusTotalAmountQueryAsync(plexusTotalAmountFunction: PlexusTotalAmountFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<PlexusTotalAmountFunction, BigInteger>(plexusTotalAmountFunction, blockParameterVal)
            
        member this.PrivateClaimPlxRequestAsync(privateClaimPlxFunction: PrivateClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(privateClaimPlxFunction);
        
        member this.PrivateClaimPlxRequestAndWaitForReceiptAsync(privateClaimPlxFunction: PrivateClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(privateClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.PrivateTotalClaimableAmountQueryAsync(privateTotalClaimableAmountFunction: PrivateTotalClaimableAmountFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<PrivateTotalClaimableAmountFunction, BigInteger>(privateTotalClaimableAmountFunction, blockParameterVal)
            
        member this.SeedClaimPlxRequestAsync(seedClaimPlxFunction: SeedClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(seedClaimPlxFunction);
        
        member this.SeedClaimPlxRequestAndWaitForReceiptAsync(seedClaimPlxFunction: SeedClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(seedClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.SeedTotalClaimableAmountQueryAsync(seedTotalClaimableAmountFunction: SeedTotalClaimableAmountFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<SeedTotalClaimableAmountFunction, BigInteger>(seedTotalClaimableAmountFunction, blockParameterVal)
            
        member this.SetAirdropAmountMappingRequestAsync(setAirdropAmountMappingFunction: SetAirdropAmountMappingFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(setAirdropAmountMappingFunction);
        
        member this.SetAirdropAmountMappingRequestAndWaitForReceiptAsync(setAirdropAmountMappingFunction: SetAirdropAmountMappingFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(setAirdropAmountMappingFunction, cancellationTokenSourceVal);
        
        member this.SetKolsInvestRequestAsync(setKolsInvestFunction: SetKolsInvestFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(setKolsInvestFunction);
        
        member this.SetKolsInvestRequestAndWaitForReceiptAsync(setKolsInvestFunction: SetKolsInvestFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(setKolsInvestFunction, cancellationTokenSourceVal);
        
        member this.SetLockupTimestampRequestAsync(setLockupTimestampFunction: SetLockupTimestampFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(setLockupTimestampFunction);
        
        member this.SetLockupTimestampRequestAndWaitForReceiptAsync(setLockupTimestampFunction: SetLockupTimestampFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(setLockupTimestampFunction, cancellationTokenSourceVal);
        
        member this.SetOwnerRequestAsync(setOwnerFunction: SetOwnerFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(setOwnerFunction);
        
        member this.SetOwnerRequestAndWaitForReceiptAsync(setOwnerFunction: SetOwnerFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(setOwnerFunction, cancellationTokenSourceVal);
        
        member this.SetPrivateInvestRequestAsync(setPrivateInvestFunction: SetPrivateInvestFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(setPrivateInvestFunction);
        
        member this.SetPrivateInvestRequestAndWaitForReceiptAsync(setPrivateInvestFunction: SetPrivateInvestFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(setPrivateInvestFunction, cancellationTokenSourceVal);
        
        member this.SetSeedInvestRequestAsync(setSeedInvestFunction: SetSeedInvestFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(setSeedInvestFunction);
        
        member this.SetSeedInvestRequestAndWaitForReceiptAsync(setSeedInvestFunction: SetSeedInvestFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(setSeedInvestFunction, cancellationTokenSourceVal);
        
        member this.SetSignerRequestAsync(setSignerFunction: SetSignerFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(setSignerFunction);
        
        member this.SetSignerRequestAndWaitForReceiptAsync(setSignerFunction: SetSignerFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(setSignerFunction, cancellationTokenSourceVal);
        
        member this.SignerConfirmRequestAsync(signerConfirmFunction: SignerConfirmFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(signerConfirmFunction);
        
        member this.SignerConfirmRequestAndWaitForReceiptAsync(signerConfirmFunction: SignerConfirmFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(signerConfirmFunction, cancellationTokenSourceVal);
        
        member this.TeamClaimPlxRequestAsync(teamClaimPlxFunction: TeamClaimPlxFunction): Task<string> =
            this.ContractHandler.SendRequestAsync(teamClaimPlxFunction);
        
        member this.TeamClaimPlxRequestAndWaitForReceiptAsync(teamClaimPlxFunction: TeamClaimPlxFunction, ?cancellationTokenSource : CancellationTokenSource): Task<TransactionReceipt> =
            let cancellationTokenSourceVal = defaultArg cancellationTokenSource null
            this.ContractHandler.SendRequestAndWaitForReceiptAsync(teamClaimPlxFunction, cancellationTokenSourceVal);
        
        member this.TeamReleaseTimeQueryAsync(teamReleaseTimeFunction: TeamReleaseTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<TeamReleaseTimeFunction, BigInteger>(teamReleaseTimeFunction, blockParameterVal)
            
        member this.TeamTotalClaimedQueryAsync(teamTotalClaimedFunction: TeamTotalClaimedFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<TeamTotalClaimedFunction, BigInteger>(teamTotalClaimedFunction, blockParameterVal)
            
        member this.TeamUpdateLastClaimTimeQueryAsync(teamUpdateLastClaimTimeFunction: TeamUpdateLastClaimTimeFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<TeamUpdateLastClaimTimeFunction, BigInteger>(teamUpdateLastClaimTimeFunction, blockParameterVal)
            
        member this.ThreeMonthAfterQueryAsync(threeMonthAfterFunction: ThreeMonthAfterFunction, ?blockParameter: BlockParameter): Task<BigInteger> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<ThreeMonthAfterFunction, BigInteger>(threeMonthAfterFunction, blockParameterVal)
            
        member this.ViewSignerQueryAsync(viewSignerFunction: ViewSignerFunction, ?blockParameter: BlockParameter): Task<List<string>> =
            let blockParameterVal = defaultArg blockParameter null
            this.ContractHandler.QueryAsync<ViewSignerFunction, List<string>>(viewSignerFunction, blockParameterVal)
            
    

