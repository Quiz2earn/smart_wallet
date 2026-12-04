// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

error NotOwner();

error AlreadyPaused();

error InvalidAddress();

error ContractPaused();

error NotWhitelisted();

error AlreadyUnpaused();

error InsufficientBalance();

error MinimumExceedsLimit();

error WithdrawalBelowMinimum();

error WithdrawalLimitExceeded();

error DailyWithdrawalLimitReached();



contract SmartWallet
{
    address public owner;

    bool public paused;

    mapping(address => bool) public whitelist;

    uint256 public whitelistCount;

    uint256 public totalDeposits;

    uint256 public totalDepositedAmount;

    uint256 public lastDepositTime;

    uint256 public pauseStateChanges;

    uint256 public lastPauseStateChangeTime;

    uint256 public totalWithdrawnAmount;

    uint256 public totalFullWithdrawals;

    uint256 public withdrawalLimit;

    uint256 public minimumWithdrawal;

    uint256 public lastWithdrawalTime;

    uint256 public totalFullWithdrawals;

    uint256 public lastFullWithdrawalTime;

    uint256 public lastDailyWithdrawalTime;

    uint256 public minimumWithdrawalUpdates;

    uint256 public dailyWithdrawalLimitUpdates;

    uint256 public dailyWithdrawalLimitUpdatedAt;

    uint256 public dailyWithdrawalLimit;

    uint256 public dailyWithdrawalCount;
    
    uint256 public lastWithdrawalDay;

    event Deposit(address indexed sender, uint256 amount);

    event DepositCountUpdated(uint256 totalDeposits);

    event WithdrawalTimeUpdated(uint256 timestamp);

    event WhitelistUpdated(address indexed account, bool status);

    event MinimumWithdrawalUpdated(
    uint256 oldMinimum,
    uint256 newMinimum
    uint256 public minimumWithdrawalUpdatedAt;
    );

    event FullWithdrawal(
    address indexed owner,
    uint256 amount,
    uint256 timestamp
    );

    event WithdrawalCheck(
    address indexed account,
    uint256 amount,
    bool eligible
    );

    event DailyWithdrawalLimitUpdated(
    uint256 oldLimit,
    uint256 newLimit
    );




    event DailyWithdrawalRecorded(
    address indexed account,
    uint256 withdrawalCount,
    uint256 timestamp
    );







    function pause() external 
        {
                if (msg.sender != owner) revert 
            NotOwner();
    
                if (paused) revert AlreadyPaused();
    
                whitelist[msg.sender] = true;
            
                paused = true;

                pauseStateChanges++;

                lastPauseStateChangeTime = block.timestamp;
            
                emit Paused(msg.sender);
            
                Withdrawal[] private withdrawals;
        }



    function unpause() external 
        {
            if (msg.sender != owner) revert NotOwner();
            if (!paused) revert AlreadyUnpaused();
        
            paused = false;

            pauseStateChanges++;

            lastPauseStateChangeTime = block.timestamp;
        
            emit Unpaused(msg.sender);
        }






    function getLastPauseStateChangeTime() external view returns (uint256) 
        {
            return lastPauseStateChangeTime;
        }







    function getAvailableBalance() external view returns (uint256) 
        {
            if (paused) {
                return 0;
            }
        
            return address(this).balance;
        }







    function setWhitelist(address account, bool status) external
        {
                if (msg.sender != owner) revert NotOwner();
                if (account == address(0)) revert InvalidAddress();
            
                bool previousStatus = whitelist[account];
            
                whitelist[account] = status;
            
                if (status && !previousStatus) 
                {
                    whitelistCount++;
                }
            
                if (!status && previousStatus)     
                {
                    whitelistCount--;
                }
            
                emit WhitelistUpdated(account, status);
        }




    
    event OwnershipTransferred(
        address indexed previousOwner,
        address indexed newOwner);

    event Paused(address indexed account);

    event Unpaused(address indexed account);

    event WithdrawalLimitUpdated(uint256 oldLimit, uint256 newLimit);





    struct Withdrawal
        {
        uint256 amount;
        uint256 timestamp;
        }





    constructor() 
        {
            owner = msg.sender;
    
            withdrawalLimit = 10 ether;
    
            minimumWithdrawal = 0.01 ether;

            dailyWithdrawalLimit = 5;
    
            emit OwnershipTransferred(address(0), owner);
        }
    




    receive() external payable
        {
    
            totalDeposits++;

            totalDepositedAmount += msg.value;
    
            lastDepositTime = block.timestamp;
    
            emit Deposit(msg.sender, msg.value);
    
            emit DepositCountUpdated(totalDeposits);
        }








    function canWithdraw(uint256 amount) external returns (bool) 
        {
            bool eligible = !paused
                && whitelist[msg.sender]
                && amount >= minimumWithdrawal
                && amount <= withdrawalLimit
                && address(this).balance >= amount;
        
            emit WithdrawalCheck(msg.sender, amount, eligible);
        
            return eligible;
        }












    function getTotalFullWithdrawals() external view returns (uint256) 

        {
            return totalFullWithdrawals;
        }






    function setDailyWithdrawalLimit(uint256 newLimit) external 
        {
            if (msg.sender != owner) revert NotOwner();
        
            uint256 oldLimit = dailyWithdrawalLimit;
            dailyWithdrawalLimit = newLimit;

            dailyWithdrawalLimitUpdates++;

            dailyWithdrawalLimitUpdatedAt = block.timestamp;
        
            emit DailyWithdrawalLimitUpdated(oldLimit, newLimit);
        }






    function getDailyWithdrawalLimitUpdates() external view returns (uint256) 
        {
            return dailyWithdrawalLimitUpdates;
        }




    function getDailyWithdrawalLimitUpdatedAt() external view returns (uint256) 
        {
            return dailyWithdrawalLimitUpdatedAt;
        }



    function getTotalWithdrawnAmount() external view returns (uint256) 

        {
            return totalWithdrawnAmount;
        }







    function getLastFullWithdrawalTime() external view returns (uint256) 

        {
            return lastFullWithdrawalTime;
        }









    function getDailyWithdrawalCount() external view returns (uint256) 
        {
            uint256 currentDay = block.timestamp / 1 days;
        
            if (currentDay != lastWithdrawalDay) {
                return 0;
            }
        
            return dailyWithdrawalCount;
        }






    function getRemainingDailyWithdrawals() external view returns (uint256) 
        {
            if (block.timestamp / 1 days != lastWithdrawalDay) 
                {
                    return dailyWithdrawalLimit;
                }
        
            if (dailyWithdrawalCount >= dailyWithdrawalLimit) 
                {
                    return 0;
                }
        
            return dailyWithdrawalLimit - dailyWithdrawalCount;
        }







    function hasDailyWithdrawalLimitBeenUpdated() external view returns (bool) 
        {
            return dailyWithdrawalLimitUpdatedAt > 0;
        }









    function getDailyWithdrawalInfo()
            external
            view
            returns (
                uint256 dailyLimit,
                uint256 withdrawalsToday,
                uint256 remainingWithdrawals,
                uint256 lastWithdrawalTime,
                uint256 lastLimitUpdateTime
            )
        {
            uint256 currentCount = getDailyWithdrawalCount();
        
            uint256 remaining = currentCount >= dailyWithdrawalLimit
                ? 0
                : dailyWithdrawalLimit - currentCount;
        
            return (
                dailyWithdrawalLimit,
                currentCount,
                remaining,
                lastDailyWithdrawalTime,
                dailyWithdrawalLimitUpdatedAt
            );
        }











    function getDailyWithdrawalLimitUpdateInfo()
        external
        view
        returns (
            uint256 updateCount,
            uint256 lastUpdateTime,
            bool hasBeenUpdated
        )
        {
            return (
                dailyWithdrawalLimitUpdates,
                dailyWithdrawalLimitUpdatedAt,
                dailyWithdrawalLimitUpdates > 0
            );
        }










    function canWithdrawAll() external view returns (bool) 
        {
            if (msg.sender != owner) return false;
            if (paused) return false;
            if (!whitelist[msg.sender]) return false;
            if (address(this).balance == 0) return false;
        
            uint256 currentDay = block.timestamp / 1 days;
        
            if 
            (
                currentDay == lastWithdrawalDay &&
                dailyWithdrawalCount >= dailyWithdrawalLimit
            ) 

            {
                return false;
            }


            return true;
        }





















    function getLastDepositTime() external view returns (uint256) 

        {
            return lastDepositTime;
        }









    function canWithdrawToday() external view returns (bool) 
        {
            uint256 currentDay = block.timestamp / 1 days;
        
            if (currentDay != lastWithdrawalDay) {
                return dailyWithdrawalLimit > 0;
            }
        
            return dailyWithdrawalCount < dailyWithdrawalLimit;
        }
        









    function getPauseStateChanges() external view returns (uint256) 
        {
            return pauseStateChanges;
        }






    function hasSufficientBalance(uint256 amount) external view returns (bool) 

        {
            return address(this).balance >= amount;
        }
        





    function getTotalDepositedAmount() external view returns (uint256)   

        {
            return totalDepositedAmount;
        }







    function getNetDepositedAmount() external view returns (uint256) 

        {
            return totalDepositedAmount - totalWithdrawnAmount;
        }







    function setMinimumWithdrawal(uint256 newMinimum) external
        {
            if (msg.sender != owner) revert NotOwner();
        
            if (newMinimum > withdrawalLimit) {
                revert MinimumExceedsLimit();
            }
        
            uint256 oldMinimum = minimumWithdrawal;
            minimumWithdrawal = newMinimum;

            minimumWithdrawalUpdates++;    
            uint256 public minimumWithdrawalUpdatedAt;
        
            emit MinimumWithdrawalUpdated(oldMinimum, 
            newMinimum);
        }







    function getMinimumWithdrawalUpdates() external view returns (uint256)
        {
            return minimumWithdrawalUpdates;
        }







    function getWalletStatus()
            external
            view
            returns (
                address currentOwner,
                uint256 balance,
                bool isPaused,
                uint256 minWithdrawal,
                uint256 maxWithdrawal,
                uint256 deposits,
                uint256 withdrawalCount
            )
        {
            return (
                owner,
                address(this).balance,
                paused,
                minimumWithdrawal,
                withdrawalLimit,
                totalDeposits,
                withdrawals.length
            );
        }







    function withdraw(uint256 amount) external
        {
            if (msg.sender != owner) revert NotOwner();
    
            if (address(this).balance < amount) 
                {
                    revert InsufficientBalance();
                }
    
            if (address(this).balance < amount) 
                {
                    revert InsufficientBalance();
                }

            uint256 currentDay = block.timestamp / 1 days;

            if (currentDay != lastWithdrawalDay) 
                {
                    dailyWithdrawalCount = 0;
                    lastWithdrawalDay = currentDay;
                }
            
            if (dailyWithdrawalCount >= dailyWithdrawalLimit) 
                {
                    revert DailyWithdrawalLimitReached();
                }
            
            dailyWithdrawalCount++;

            lastDailyWithdrawalTime = block.timestamp;

            emit DailyWithdrawalRecorded(
            msg.sender,
            dailyWithdrawalCount,
            block.timestamp
            );
    
            payable(owner).transfer(amount);

            totalWithdrawnAmount += balance;

            totalWithdrawnAmount += amount;    

            emit Withdraw(owner, amount);
    
            lastWithdrawalTime = block.timestamp;
    
            emit WithdrawalTimeUpdated(block.timestamp);
    
            withdrawals.push(
                Withdrawal({
                amount: amount,
                timestamp: block.timestamp
                })
            );
        }







    function withdrawAll() external 
        {
            if (msg.sender != owner) revert NotOwner();
        
            if (paused) revert ContractPaused();
        
            if (!whitelist[msg.sender]) revert NotWhitelisted();
        
            uint256 balance = address(this).balance;

        
            if (balance == 0)
                {
                    revert InsufficientBalance();
                }


            uint256 currentDay = block.timestamp / 1 days;

            if (currentDay != lastWithdrawalDay) 
                {
                    dailyWithdrawalCount = 0;
                    lastWithdrawalDay = currentDay;
                }
            
            if (dailyWithdrawalCount >= dailyWithdrawalLimit) 
                {
                    revert DailyWithdrawalLimitReached();
                }
            
            dailyWithdrawalCount++;

            lastDailyWithdrawalTime = block.timestamp;

            emit DailyWithdrawalRecorded(
            msg.sender,
            dailyWithdrawalCount,
            block.timestamp
            );


            payable(owner).transfer(balance);

            totalFullWithdrawals++;

            lastFullWithdrawalTime = block.timestamp;
        
            emit Withdraw(owner, balance);

            emit FullWithdrawal(owner, balance, block.timestamp);
        
            withdrawals.push
            (
                Withdrawal
                ({
                    amount: balance,
                    timestamp: block.timestamp
                })
            );
        
            lastWithdrawalTime = block.timestamp;
        
            emit WithdrawalTimeUpdated(block.timestamp);
        }







    function transferOwnership(address newOwner) external 
        {
            if (msg.sender != owner) revert NotOwner();
            if (newOwner == address(0)) revert InvalidAddress();
    
            address oldOwner = owner;
            owner = newOwner;
    
            emit OwnershipTransferred(oldOwner, newOwner);
        }








    function getBalance() external view returns (uint256) 
        {
            return address(this).balance;
        }









    function getOwner() external view returns (address) 
        {
            return owner;
        }






    function getWithdrawalCount() external view returns (uint256)
        {
        return withdrawals.length;
        }







    function getWithdrawal(uint256 index)
        external
        view
        returns (uint256 amount, uint256 timestamp)
        {
        Withdrawal memory record = withdrawals[index];
    
        return (record.amount, record.timestamp);
        }






    function setWithdrawalLimit(uint256 newLimit) external 
        {
            if (msg.sender != owner) revert NotOwner();
        
            uint256 oldLimit = withdrawalLimit;
            withdrawalLimit = newLimit;
        
            emit WithdrawalLimitUpdated(oldLimit, newLimit);
        }








    function getLastWithdrawalTime() external view returns (uint256) 
        {
        return lastWithdrawalTime;
        }








    function getTotalDeposits() external view returns (uint256)   
        {
        return totalDeposits;
        }






    function isWhitelisted(address account) external view returns (bool)
        {
        return whitelist[account];
        }

}
