// SPDX-License-Identifier: MIT
pragma solidity 0.8.5;

// ============ External Imports ============
import {IManifoldMarket} from "../external/interfaces/IManifoldMarket.sol";

// ============ Internal Imports ============
import {IMarketWrapper} from "./IMarketWrapper.sol";

contract ManifoldMarketWrapper is IMarketWrapper {
    // ============ Internal Immutables ============

    IManifoldMarket internal immutable market;

    // ======== Constructor =========

    constructor(address _manifoldMarket) {
        market = IManifoldMarket(_manifoldMarket);
    }

    // ======== External Functions =========

    /**
     * @notice Determine whether there is an existing auction
     * for this token on the market
     * @return TRUE if the auction exists
     */
    function auctionExists(uint256 auctionId)
        public
        view
        returns (bool)
    {
        IManifoldMarket.Listing memory _auction =
            market.getListing(auctionId);
        return _auction.details.type_ == 1;
    }

    /**
     * @notice Determine whether the given auctionId is
     * an auction for the tokenId + nftContract
     * @return TRUE if the auctionId matches the tokenId + nftContract
     */
    function auctionIdMatchesToken(
        uint256 auctionId,
        address nftContract,
        uint256 tokenId
    ) public view override returns (bool) {

        IManifoldMarket.Listing memory _auction =
            market.getListing(auctionId);
        return _auction.token.id == tokenId && _auction.token.address_ == nftContract;
    }

    /**
     * @notice Query the current highest bidder for this auction
     * @return highest bidder
     */
    function getCurrentHighestBidder(uint256 auctionId)
        external
        view
        override
        returns (address)
    {
        IManifoldMarket.Listing memory _auction =
            market.getListing(auctionId);
        return _auction.bid.bidder;
    }

    /**
     * @notice Calculate the minimum next bid for this auction
     * @return minimum bid amount
     */
    function getMinimumBid(uint256 auctionId)
        external
        view
        override
        returns (uint256)
    {
        return market.getListingCurrentPrice(auctionId);
    }

    /**
     * @notice Submit bid to Market contract
     */
    function bid(uint256 auctionId, uint256 bidAmount) external override {
        (bool success, bytes memory returnData) =
            address(market).call{value: bidAmount}(
                abi.encodeWithSignature("bid(uint256, bool)", auctionId, false)
            );
        require(success, string(returnData));
    }

    /**
     * @notice Determine whether the auction has been finalized
     * @return TRUE if the auction has been finalized
     */
    function isFinalized(uint256 auctionId)
        external
        view
        override
        returns (bool)
    {
        IManifoldMarket.Listing memory _auction =
            market.getListing(auctionId);
        return _auction.finalized;
    }

    /**
     * @notice Finalize the results of the auction
     */
    function finalize(uint256 auctionId) external override {
        market.finalize(auctionId);
    }
}
