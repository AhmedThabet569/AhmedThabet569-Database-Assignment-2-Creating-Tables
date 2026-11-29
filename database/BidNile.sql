USE master;
GO
DROP DATABASE IF EXISTS BidNile;
GO
CREATE DATABASE BidNile;
GO
USE BidNile;
GO
CREATE SCHEMA MemberShip;
GO
CREATE SCHEMA Operations;
GO
CREATE SCHEMA Catalogs;
GO
CREATE SCHEMA Sales;
GO
CREATE TABLE Membership.City(
      CityId  INT IDENTITY(1,1)
        CONSTRAINT PK_City_Id PRIMARY KEY (CityId),
     [Name] NVARCHAR(60) NOT NULL,
     CountryCode CHAR(2) NOT NULL  
        CONSTRAINT CK_City_Code CHECK (CountryCode IN ('EG', 'SA', 'AE'))  
    CONSTRAINT UQ_Cities_Country_City UNIQUE (CountryCode, [Name])
);
GO

CREATE TABLE Membership.Members (
    MemberId UNIQUEIDENTIFIER    NOT NULL
        CONSTRAINT PK_Members_MemberId PRIMARY KEY (MemberId)
        CONSTRAINT DF_MEMEBERS_ID DEFAULT NEWSEQUENTIALID(),
    FullName NVARCHAR(100) NOT NULL,
    Email VARCHAR(254) NOT NULL 
        CONSTRAINT UK_Members_Email  UNIQUE (Email),
    Mobile VARCHAR(16) NOT NULL
       CONSTRAINT CK_Users_Mobile_Format CHECK (
            mobile LIKE '+[0-9]%' 
            AND mobile NOT LIKE '+%[^0-9]%'
            AND LEN(mobile) BETWEEN 8 AND 16
        ),
     NationalIdOrPassport VARCHAR(50) NOT NULL
        CONSTRAINT UK_Members_NationalIdOrPassport  UNIQUE (NationalIdOrPassport), 
    BirthDate DATE  NOT NULL
        CONSTRAINT CK_Members_BirthDate CHECK (DATEDIFF(YEAR, BirthDate, GETDATE()) >= 18), 
    IsVerified BIT NOT NULL
		CONSTRAINT DF_Members_IsVerified DEFAULT 0,
    RegisteredAt DATETIME2(3) NOT NULL  
);
GO
CREATE TABLE Membership.Wallet(
    MemberId  UNIQUEIDENTIFIER  NOT NULL ,
	Balance    DECIMAL(12, 2) NOT NULL
        CONSTRAINT CK_Wallet_Balance_NoTNegative  CHECK (Balance > 0),
    HeldAmount  DECIMAL(12, 2) NOT NULL,
        CONSTRAINT   CK_HeldAmount_Balance_NoTNegative CHECK (HeldAmount > 0),
        CONSTRAINT  CK_HeldAmount_NeverGraterThan_Balance CHECK ( HeldAmount < Balance), 
    CurrencyCode CHAR(3) NULL 
      CONSTRAINT DF_Wallet_CurrencyCode  DEFAULT 'EGP',
    LastUpdatedAt DATETIME2    NULL 
);
GO

CREATE TABLE Operations.Warehouse(
    WarehouseId   INT IDENTITY(1,1)
        CONSTRAINT PK_Warehouse_WarehouseId PRIMARY KEY (WarehouseId),
	[Name] NVARCHAR(80) NOT NULL ,
	Capacity INT NOT NULL ,
		CONSTRAINT CK_Warehouse_Capacity CHECK (Capacity > 0),
	Latitude FLOAT  NULL
		CONSTRAINT CK_Warehouse_Latitude CHECK (Latitude BETWEEN -90 AND 90),
	Longitude  FLOAT  NULL
		CONSTRAINT CK_Warehouse_Longitude CHECK (Longitude BETWEEN -180 AND 180),
	 CityId INT NOT NULL
		CONSTRAINT FK_Warehouse_City FOREIGN KEY (CityId)
			REFERENCES Membership.City(CityId),
	MangerID UNIQUEIDENTIFIER   NOT NULL,
	StartDate DateTime2(3) NULL 
);
GO
CREATE TABLE Operations.Employee(
     MemberID UNIQUEIDENTIFIER    NOT NULL 
		CONSTRAINT PK_Employee PRIMARY KEY (MemberID),
		--CONSTRAINT FK_Employee_Members FOREIGN KEY (MemberID)
		--	REFERENCES Membership.Members(MemberID),
	WarehouseId   INT  NOT NULL 
);
GO

CREATE TABLE Catalogs.Category (
    CategoryId INT NOT NULL
		CONSTRAINT PK_Category PRIMARY KEY (CategoryId),
		--CONSTRAINT FK_Category_Parent FOREIGN KEY (ParentCategoryId)
		--	REFERENCES dbo.Category(CategoryId)
	ParentCategoryId INT NULL,   
	NameEn NVARCHAR(100) NOT NULL,
    NameAr NVARCHAR(100) NOT NULL,
    CommissionRate DECIMAL(5, 2) NOT NULL 
		CONSTRAINT DF_Category_CommissionRate DEFAULT 0.00,
		CONSTRAINT CK_Category_CommissionRate CHECK (CommissionRate BETWEEN 0 AND 30),
	
    CONSTRAINT CK_Category_NoSelfParent
        CHECK (
            ParentCategoryId IS NULL
            OR ParentCategoryId <> CategoryId
        )
);
GO

CREATE TABLE Catalogs.Item(
    ItemId INT NOT NULL
		CONSTRAINT PK_Item PRIMARY KEY (ItemId),
    Title NVARCHAR(150) NOT NULL,
    [Description]  NVARCHAR(MAX) NOT NULL,
	ConditionScore   TINYINT NOT NULL 
		CONSTRAINT CK_Item_ConditionScore  CHECK (ConditionScore BETWEEN 0 AND 10),
	Specifications NVARCHAR(MAX) NOT NULL 
        CONSTRAINT  CK_Item_Specifications CHECK (ISJSON(Specifications) = 1),
	 CategoryId INT NOT NULL ,
	--CONSTRAINT FK_Item_Category FOREIGN KEY (CategoryId)
	--		REFERENCES Catalogs.Category(CategoryId),
	SellerId UNIQUEIDENTIFIER NOT NULL ,
	--	CONSTRAINT FK_Item_Members FOREIGN KEY (SellerId)
	--			REFERENCES Membership.Members(MemberId),
	 InspectBy UNIQUEIDENTIFIER NOT NULL ,
	--	CONSTRAINT FK_Item_Members FOREIGN KEY (InspectBy)
	--			REFERENCES Membership.Members(MemberId),
	WarehouseId INT NOT NULL ,
	--	CONSTRAINT FK_Item_WarehouseId FOREIGN KEY (CategoryId)
	--			REFERENCES Operations.Warehouse(CategoryId),
	ListedAt DateTime2(3) NOT NULL
   );
GO



CREATE TABLE Catalogs.Photos(
    ItemId INT NOT NULL,
		--CONSTRAINT FK_Photos_Item FOREIGN KEY (ItemId)
		--		REFERENCES Catalogs.Item(ItemId),
   Position INT NOT NULL
    CONSTRAINT CK_Photos_Position CHECK (Position BETWEEN 1 AND 20),
   IsMain BIT NULL
	CONSTRAINT DF_Photos_IsMain DEFAULT  0,
	PhotoUrl VARCHAR(500)   COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	CONSTRAINT PK_Photos PRIMARY KEY (ItemId, Position)
	);
GO

CREATE TABLE Sales.Auction(
    AuctionId INT NOT NULL	
		CONSTRAINT PK_Auction PRIMARY KEY (AuctionId),
	StartingPrice DECIMAL(12,2) NOT NULL
		    CONSTRAINT CK_Auction_StartingPrice CHECK (StartingPrice > 0),
	ReservePrice DECIMAL(12,2) NOT NULL,
	 BidIncrement DECIMAL(12,2) NOT NULL
			CONSTRAINT DF_Auction_BidIncrement DEFAULT 50.00,
	StartAt DATETIMEOFFSET(0) NOT NULL,

    EndAt DATETIMEOFFSET(0) NOT NULL,
	Status VARCHAR(20) 
		CONSTRAINT DF_Auction_Status DEFAULT 'Draft',
	ItemId INT NOT NULL,
		--CONSTRAINT FK_Auction_Item FOREIGN KEY (ItemId)
		--		REFERENCES Catalogs.Item(ItemId)
	CONSTRAINT CK_Auction_ReservePrice CHECK (ReservePrice > StartingPrice),
     CONSTRAINT CK_Auction_EndAt CHECK (EndAt > StartAt),
	 		CONSTRAINT CK_Auction_Status CHECK (status IN ('Draft', 'Live', 'Ended', 'Cancelled')),
);
GO

CREATE TABLE Sales.Bid(
    BidId BIGINT IDENTITY(1,1) NOT NULL	
		CONSTRAINT PK_Bid PRIMARY KEY (BidId),
	Amount DECIMAL(12,2) NOT NULL UNIQUE
		CONSTRAINT CK_Bid_Amount CHECK (Amount > 0),
	Device_IP VARCHAR(45) NOT NULL,
	 Placed_at DATETIMEOFFSET(3) NOT NULL DEFAULT SYSDATETIMEOFFSET(),
	 AuctionId INT NOT NULL	 ,
		--CONSTRAINT FK_Bid_Auction FOREIGN KEY (AuctionId)
		--		REFERENCES Sales.Auction(AuctionId),
	 MemberID UNIQUEIDENTIFIER    NOT NULL 
		--CONSTRAINT FK_Bid_Members FOREIGN KEY (MemberID)
		--		REFERENCES Membership.Members(ItemId)
);
GO

CREATE TABLE Sales.Followers(
    FollowerId INT NOT NULL	
		CONSTRAINT PK_FollowerId PRIMARY KEY (FollowerId),
	Follow_at DATETIMEOFFSET(3) NOT NULL DEFAULT SYSDATETIMEOFFSET(),
	AuctionId INT NOT NULl,
		--CONSTRAINT FK_Followers_Auction FOREIGN KEY (AuctionId)
		--	REFERENCES Sales.Auction(AuctionId),
	MemberID UNIQUEIDENTIFIER    NOT NULL 
		--CONSTRAINT FK_Bid_Members FOREIGN KEY (MemberID)
		--		REFERENCES Membership.Members(ItemId)
);
GO

---- task 3.1 
ALTER  TABLE Membership.Wallet
ADD CONSTRAINT FK_Wallet_Members FOREIGN KEY (MemberId)
	REFERENCES Membership.Members(MemberId)
	ON DELETE CASCADE;
GO

ALTER  TABLE Operations.Warehouse
ADD CONSTRAINT FK_Warehouse_Members FOREIGN KEY (MangerId)
	REFERENCES Membership.Members(MemberId)
	ON DELETE CASCADE;
GO

ALTER  TABLE Operations.Employee
ADD CONSTRAINT FK_Employee_Members FOREIGN KEY (MemberId)
	REFERENCES Membership.Members(MemberId)
	ON DELETE CASCADE;
GO


ALTER  TABLE Operations.Employee
ADD CONSTRAINT FK_Employee_Warehouse FOREIGN KEY (WarehouseId)
	REFERENCES Operations.Warehouse(WarehouseId)
	ON DELETE NO ACTION;
GO


ALTER  TABLE Catalogs.Category
ADD CONSTRAINT  FK_Category_Parent FOREIGN KEY (ParentCategoryId)
		REFERENCES Catalogs.Category(CategoryId)
	ON DELETE NO ACTION;
GO


ALTER  TABLE Catalogs.Item
ADD CONSTRAINT   FK_Item_Category FOREIGN KEY (CategoryId)
	REFERENCES Catalogs.Category(CategoryId)
	ON DELETE  NO ACTION;
GO


ALTER  TABLE Catalogs.Item
ADD CONSTRAINT  FK_Item_Members FOREIGN KEY (SellerId)
	 	REFERENCES Membership.Members(MemberId)
	ON DELETE NO ACTION;
GO

ALTER  TABLE Catalogs.Item
ADD   CONSTRAINT FK_Item_Inspector FOREIGN KEY (InspectBy)
	REFERENCES Membership.Members(MemberId)
	ON DELETE NO ACTION;
GO

ALTER  TABLE Catalogs.Item
ADD   CONSTRAINT  FK_Item_WarehouseId FOREIGN KEY (WarehouseId)
		REFERENCES Operations.Warehouse(WarehouseId)
	ON DELETE NO ACTION;
GO

ALTER  TABLE Sales.Auction
ADD  CONSTRAINT FK_Auction_Item FOREIGN KEY (ItemId)
			REFERENCES Catalogs.Item(ItemId)
	ON DELETE CASCADE;
GO

ALTER  TABLE Sales.Bid
ADD CONSTRAINT FK_Bid_Auction FOREIGN KEY (AuctionId)
		REFERENCES Sales.Auction(AuctionId)
	ON DELETE CASCADE;
GO

ALTER  TABLE Sales.Bid
ADD CONSTRAINT FK_Bid_Members FOREIGN KEY (MemberID)
		REFERENCES Membership.Members(MemberID)
	ON DELETE CASCADE;
GO

ALTER  TABLE Sales.Followers
ADD CONSTRAINT FK_Followers_Members FOREIGN KEY (MemberID)
		REFERENCES Membership.Members(MemberID)
	ON DELETE CASCADE;
GO

ALTER  TABLE Sales.Followers
ADD CONSTRAINT FK_Followers_Auction FOREIGN KEY (AuctionId)
		REFERENCES Sales.Auction(AuctionId)
	ON DELETE CASCADE;
GO

ALTER TABLE Membership.Members 
ADD AppLang VARCHAR(2) NOT NULL
  CONSTRAINT DF_Members_AppLang DEFAULT 'ar';
GO

ALTER TABLE Catalogs.Item
ADD IsFeatured BIT NOT NULL
 CONSTRAINT DF_Item_IsFeatured DEFAULT 0;
GO



Exec sp_rename 'Sales.Bid.Device_IP', 'DeviceIp' ,'COLUMN'
GO
ALTER TABLE Operations.Warehouse
DROP CONSTRAINT CK_Warehouse_Capacity;
GO
Exec sp_rename 'Operations.Warehouse.Capacity', 'MaxItems' ,'COLUMN'
GO

ALTER TABLE Membership.Members 
ALTER COLUMN FullName NVARCHAR(150) NOT NULL;
GO

ALTER TABLE Operations.Warehouse
ALTER COLUMN MaxItems  SMALLINT  NOT NULL;
GO 
 ALTER TABLE Operations.Warehouse
ADD  CONSTRAINT  CK_Warehouse_MaxItems CHECK (MaxItems > 0);
GO
ALTER TABLE Catalogs.Category 
DROP CONSTRAINT CK_Category_CommissionRate;
GO

ALTER TABLE Catalogs.Category 
ADD  CONSTRAINT  CK_Category_CommissionRate CHECK (CommissionRate BETWEEN 0 AND 25);
GO

ALTER TABLE Sales.Auction
DROP CONSTRAINT DF_Auction_Status;
GO

ALTER TABLE Sales.Auction
DROP CONSTRAINT CK_Auction_status;
GO

ALTER TABLE Sales.Auction
 ADD CONSTRAINT DF_Auction_DF_Status DEFAULT 'PendingReview' FOR status;
 GO 
 ALTER TABLE Sales.Auction
 ADD CONSTRAINT CK_Auction_CK_Status CHECK (status IN ('Draft', 'Live', 'Ended', 'Cancelled','PendingReview'));
 GO


ALTER TABLE Sales.Auction
WITH NOCHECK
ADD
    BuyNowPrice DECIMAL(12,2) NULL,

    CONSTRAINT CK_Auction_BuyNowPrice
    CHECK (
        BuyNowPrice IS NULL
        OR BuyNowPrice > StartingPrice
    );
GO


 --- using with check in current and old data
 --- using with noCheck no check data but add condition to newer data


 ALTER TABLE  Membership.Members
 ADD CONSTRAINT UQ_Members_Mobie UNIQUE(Mobile) ;
 GO 

 ALTER TABLE  Membership.Members 

  DROP CONSTRAINT DF_Members_IsVerified;
  GO


  ALTER TABLE  Membership.Members 
 DROP  COLUMN IsVerified;
 GO

 ALTER TABLE  Membership.Members 
 ADD     VerifiedAt DATETIME2(3) NULL;
 GO 



 CREATE SCHEMA Marketing;
 GO 

 ALTER SCHEMA Marketing TRANSFER Sales.Followers;
 GO 
 ALTER SCHEMA Marketing TRANSFER Sales.Auction
 GO