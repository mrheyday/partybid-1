// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

/// @author: manifold.xyz

/**
 * Core Marketplace interface
 */     
interface IManifoldMarket {

    /**
     * @dev Listing structure
     *
     * @param id              - id of listing
     * @param seller          - the selling party
     * @param hasBid          - Whether or not the listing has at least one bid
     * @param finalized       - whether or not this listing has completed accepting bids/purchases
     * @param totalSold       - total number of items sold.  This IS NOT the number of sales.  Number of sales is totalSold/details.totalPerSale.
     * @param details         - ListingDetails.  Contains listing configuration
     * @param token           - TokenDetails.  Contains the details of token being sold
     * @param fees            - Fees.  Contains the fee configuration for the listing
     * @param receivers       - Array of ListingReceiver structs.  If provided, will distribute sales proceeds to receivers accordingly.
     * @param bid             - Active bid.  Only valid for INDIVIDUAL_AUCTION (1 bid)
     */
    struct Listing {
         uint256 id;
         address payable seller;
         uint16 _placeholder;
         bool hasBid;
         bool finalized;
         uint256 totalSold;
         ListingDetails details;
         TokenDetails token;
         Fees fees;
         ListingReceiver[] receivers;
         Bid bid;
     }

     /**
      * @dev Listing details structure
      *
      * @param type_             - Listing type
      * @param totalAvailable    - Total number of tokens available.  Must be divisible by totalPerSale. For INDIVIDUAL_AUCTION, totalAvailable must equal totalPerSale
      * @param totalPerSale      - Number of tokens the buyer will get per purchase.  Must be 1 if it is a lazy token
      * @param initialAmount     - The initial amount of the listing. For auctions, it represents the reserve price.  For DYNAMIC_PRICE listings, it must be 0.
      * @param extensionInterval - Only valid for *_AUCTION types. Indicates how long an auction will extend if a bid is made within the last <extensionInterval> seconds of the auction.
      * @param minIncrementBPS   - Only valid for *_AUCTION types. Indicates the minimum bid increase required
      * @param erc20             - If not 0x0, it indicates the erc20 token accepted for this sale
      * @param startTime         - The start time of the sale.  If set to 0, startTime will be set to the first bid/purchase.
      * @param endTime           - The end time of the sale.  If startTime is 0, represents the duration of the listing upon first bid/purchase.
      */
     struct ListingDetails {
         uint8 type_;
         uint256 totalAvailable;
         uint256 totalPerSale;
         uint256 initialAmount;
         uint48 extensionInterval;
         uint16 minIncrementBPS;
         address erc20;
         address _placeholder;
         uint48 startTime;
         uint48 endTime;
     }

     /**
      * @dev Token detail structure
      *
      * @param spec      - The spec of the token.  If it's a lazy token, it must be blank.
      * @param address_  - The contract address of the token
      * @param id        - The token id (or for a lazy asset, the asset id)
      */
     struct TokenDetails {
         string spec;
         address address_;
         uint256 id;
         bool _placeholder;
     }

     /**
      * @dev Fee configuration for listing
      *
      * @param marketplaceBPS     - Marketplace fee BPS
      */
     struct Fees {
         uint16 marketplaceBPS;
         uint16 _placeholder1;
         uint16 _placeholder2;
         uint256 _placeholder3;
     }

     /**
      * Listing receiver.  The array of listing receivers must add up to 10000 BPS if provided.
      */
     struct ListingReceiver {
         address payable receiver;
         uint16 receiverBPS;
     }

     /**
      * Represents an active bid
      *
      * @param referrer     - The referrer (no referrer is address(1))
      * @param bidder       - The bidder (no bidder is address(1))
      * @param delivered    - Whether or not the token has been delivered.
      * @param settled      - Whether or not the seller has been paid
      * @param refunded     - Whether or not the bid has been refunded
      */
     struct Bid {
         uint256 amount;
         address payable bidder;
         bool delivered;
         bool settled;
         bool refunded;
         uint48 timestamp;
         address _placeholder;
    }


    /**
     * @dev Bid on a listed item
     */
    function bid(uint256 listingId, bool increase) external payable;

    /**
     * @dev Finalize a listed item (post-purchase)
     */
    function finalize(uint256 listingId) external payable;
    
    /**
     * @dev Get listing details
     */
    function getListing(uint256 listingId) external view returns(Listing memory);

    /**
     * @dev Get the listing's current price
     */
    function getListingCurrentPrice(uint256 listingId) external view returns(uint256);

}