CREATE TABLE [AircraftTypes] (
    [AircraftTypeID] int NOT NULL IDENTITY,
    [TypeName] nvarchar(50) NOT NULL,
    [DisplayName] nvarchar(100) NULL,
    CONSTRAINT [PK_AircraftTypes] PRIMARY KEY ([AircraftTypeID])
);
GO


CREATE TABLE [Countries] (
    [CountryCode] nchar(3) NOT NULL,
    [CountryName] nvarchar(100) NOT NULL,
    [Currency] nchar(3) NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Countries] PRIMARY KEY ([CountryCode])
);
GO


CREATE TABLE [FareRules] (
    [FareRuleID] int NOT NULL IDENTITY,
    [FareCode] nvarchar(50) NOT NULL,
    [AllowChange] bit NOT NULL DEFAULT CAST(0 AS bit),
    [ChangeFee] decimal(12,2) NULL DEFAULT 0.0,
    [MinHoursBeforeChange] int NOT NULL DEFAULT 0,
    [AllowRefund] bit NOT NULL DEFAULT CAST(0 AS bit),
    [RefundFee] decimal(12,2) NULL DEFAULT 0.0,
    CONSTRAINT [PK_FareRules] PRIMARY KEY ([FareRuleID]),
    CONSTRAINT [CK_FareRule_ChangeFee_Positive] CHECK ([ChangeFee] >= 0),
    CONSTRAINT [CK_FareRule_RefundFee_Positive] CHECK ([RefundFee] >= 0)
);
GO


CREATE TABLE [PasswordResetOtp] (
    [Id] int NOT NULL IDENTITY,
    [UserId] uniqueidentifier NOT NULL,
    [OtpCode] nvarchar(100) NOT NULL,
    [ExpiredAt] datetime2 NOT NULL,
    [IsUsed] bit NOT NULL DEFAULT CAST(0 AS bit),
    [CreatedAt] datetime2 NOT NULL DEFAULT (GETUTCDATE()),
    CONSTRAINT [PK_PasswordResetOtp] PRIMARY KEY ([Id])
);
GO


CREATE TABLE [Permissions] (
    [PermissionID] int NOT NULL IDENTITY,
    [PermissionName] nvarchar(100) NOT NULL,
    [Description] nvarchar(255) NULL,
    [Module] nvarchar(50) NULL,
    CONSTRAINT [PK_Permissions] PRIMARY KEY ([PermissionID])
);
GO


CREATE TABLE [Promotions] (
    [PromotionID] int NOT NULL IDENTITY,
    [PromoCode] nvarchar(20) NOT NULL,
    [PromoName] nvarchar(100) NOT NULL,
    [Description] nvarchar(255) NULL,
    [DiscountType] nvarchar(10) NOT NULL,
    [DiscountValue] decimal(10,2) NOT NULL,
    [MinimumAmount] decimal(12,2) NULL DEFAULT 0.0,
    [MaximumDiscount] decimal(10,2) NULL,
    [UsageLimit] int NULL,
    [UsageCount] int NOT NULL DEFAULT 0,
    [UserUsageLimit] int NULL DEFAULT 1,
    [ValidFrom] datetime NOT NULL,
    [ValidTo] datetime NOT NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Promotions] PRIMARY KEY ([PromotionID]),
    CONSTRAINT [CK_Discount_Type] CHECK ([DiscountType] IN ('Percent','Fixed')),
    CONSTRAINT [CK_Discount_Value_Valid] CHECK (([DiscountType] = 'Percent' AND [DiscountValue] BETWEEN 0.01 AND 100) OR ([DiscountType] = 'Fixed' AND [DiscountValue] > 0)),
    CONSTRAINT [CK_Promo_Date_Range_Valid] CHECK ([ValidFrom] < [ValidTo]),
    CONSTRAINT [CK_Usage_Valid] CHECK ([UsageCount] <= ISNULL([UsageLimit],[UsageCount]))
);
GO


CREATE TABLE [Roles] (
    [RoleID] int NOT NULL IDENTITY,
    [RoleName] nvarchar(50) NOT NULL,
    [Description] nvarchar(255) NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Roles] PRIMARY KEY ([RoleID])
);
GO


CREATE TABLE [SeatClasses] (
    [SeatClassID] int NOT NULL IDENTITY,
    [ClassName] nvarchar(50) NOT NULL,
    [DisplayName] nvarchar(50) NOT NULL,
    [PriceMultiplier] decimal(4,2) NOT NULL DEFAULT 1.0,
    [BaggageAllowance_KG] int NULL DEFAULT 20,
    [CabinBaggageAllowance_KG] int NULL DEFAULT 7,
    [Description] nvarchar(255) NULL,
    [Features] nvarchar(500) NULL,
    CONSTRAINT [PK_SeatClasses] PRIMARY KEY ([SeatClassID]),
    CONSTRAINT [CK_PriceMultiplier_Valid] CHECK ([PriceMultiplier] > 0)
);
GO


CREATE TABLE [Services] (
    [ServiceID] int NOT NULL IDENTITY,
    [ServiceName] nvarchar(100) NOT NULL,
    [Category] nvarchar(50) NOT NULL,
    [Description] nvarchar(255) NULL,
    [BasePrice] decimal(10,2) NOT NULL DEFAULT 0.0,
    [Unit] nvarchar(20) NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Services] PRIMARY KEY ([ServiceID]),
    CONSTRAINT [CK_Service_Category] CHECK ([Category] IN ('Baggage','Meal','Priority','Insurance','Other'))
);
GO


CREATE TABLE [Airlines] (
    [AirlineID] int NOT NULL IDENTITY,
    [AirlineName] nvarchar(100) NOT NULL,
    [IATACode] nchar(2) NOT NULL,
    [CountryCode] nchar(3) NOT NULL,
    [ContactEmail] nvarchar(100) NULL,
    [ContactPhone] nvarchar(20) NULL,
    [Website] nvarchar(100) NULL,
    [LogoURL] nvarchar(255) NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Airlines] PRIMARY KEY ([AirlineID]),
    CONSTRAINT [FK_Airlines_Countries_CountryCode] FOREIGN KEY ([CountryCode]) REFERENCES [Countries] ([CountryCode]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Cities] (
    [CityCode] nchar(3) NOT NULL,
    [CityName] nvarchar(100) NOT NULL,
    [CountryCode] nchar(3) NOT NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Cities] PRIMARY KEY ([CityCode]),
    CONSTRAINT [FK_Cities_Countries_CountryCode] FOREIGN KEY ([CountryCode]) REFERENCES [Countries] ([CountryCode]) ON DELETE NO ACTION
);
GO


CREATE TABLE [RolePermissions] (
    [RoleID] int NOT NULL,
    [PermissionID] int NOT NULL,
    CONSTRAINT [PK_RolePermissions] PRIMARY KEY ([RoleID], [PermissionID]),
    CONSTRAINT [FK_RolePermissions_Permissions_PermissionID] FOREIGN KEY ([PermissionID]) REFERENCES [Permissions] ([PermissionID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_RolePermissions_Roles_RoleID] FOREIGN KEY ([RoleID]) REFERENCES [Roles] ([RoleID]) ON DELETE CASCADE
);
GO


CREATE TABLE [Aircraft] (
    [AircraftID] int NOT NULL IDENTITY,
    [AirlineID] int NOT NULL,
    [AircraftTypeID] int NOT NULL,
    [AircraftName] nvarchar(50) NULL,
    CONSTRAINT [PK_Aircraft] PRIMARY KEY ([AircraftID]),
    CONSTRAINT [FK_Aircraft_AircraftTypes_AircraftTypeID] FOREIGN KEY ([AircraftTypeID]) REFERENCES [AircraftTypes] ([AircraftTypeID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Aircraft_Airlines_AirlineID] FOREIGN KEY ([AirlineID]) REFERENCES [Airlines] ([AirlineID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Airports] (
    [AirportID] int NOT NULL IDENTITY,
    [AirportName] nvarchar(100) NOT NULL,
    [IATACode] nchar(3) NOT NULL,
    [CityCode] nchar(3) NOT NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Airports] PRIMARY KEY ([AirportID]),
    CONSTRAINT [FK_Airports_Cities_CityCode] FOREIGN KEY ([CityCode]) REFERENCES [Cities] ([CityCode]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Users] (
    [UserID] uniqueidentifier NOT NULL DEFAULT (NEWID()),
    [FullName] nvarchar(100) NOT NULL,
    [Email] nvarchar(100) NOT NULL,
    [Phone] nvarchar(20) NULL,
    [PasswordHash] nvarchar(255) NOT NULL,
    [DateOfBirth] date NULL,
    [Gender] nchar(1) NULL,
    [CityCode] nchar(3) NULL,
    [Address] nvarchar(255) NULL,
    [IsVerified] bit NOT NULL DEFAULT CAST(0 AS bit),
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    [CreatedAt] datetime2 NOT NULL DEFAULT (GETDATE()),
    [UpdatedAt] datetime NULL,
    CONSTRAINT [PK_Users] PRIMARY KEY ([UserID]),
    CONSTRAINT [CK_DateOfBirth_Valid] CHECK ([DateOfBirth] IS NULL OR [DateOfBirth] <= DATEADD(YEAR, -12, GETDATE())),
    CONSTRAINT [CK_Email_Valid] CHECK ([Email] LIKE '_%@_%._%'),
    CONSTRAINT [CK_Phone_Valid] CHECK ([Phone] IS NULL OR ([Phone] NOT LIKE '%[^0-9+()-]%' AND LEN([Phone]) BETWEEN 9 AND 15)),
    CONSTRAINT [CK_UpdatedAt_Valid] CHECK ([UpdatedAt] IS NULL OR [CreatedAt] <= [UpdatedAt]),
    CONSTRAINT [CK_Users_Gender] CHECK ([Gender] IS NULL OR [Gender] IN ('M','F','O')),
    CONSTRAINT [FK_Users_Cities_CityCode] FOREIGN KEY ([CityCode]) REFERENCES [Cities] ([CityCode]) ON DELETE NO ACTION
);
GO


CREATE TABLE [AircraftSeatConfig] (
    [ConfigID] int NOT NULL IDENTITY,
    [AircraftID] int NOT NULL,
    [SeatClassID] int NOT NULL,
    [SeatCount] int NOT NULL,
    [RowStart] int NULL,
    [RowEnd] int NULL,
    CONSTRAINT [PK_AircraftSeatConfig] PRIMARY KEY ([ConfigID]),
    CONSTRAINT [CK_SeatCount_Positive] CHECK ([SeatCount] > 0),
    CONSTRAINT [FK_AircraftSeatConfig_Aircraft_AircraftID] FOREIGN KEY ([AircraftID]) REFERENCES [Aircraft] ([AircraftID]) ON DELETE CASCADE,
    CONSTRAINT [FK_AircraftSeatConfig_SeatClasses_SeatClassID] FOREIGN KEY ([SeatClassID]) REFERENCES [SeatClasses] ([SeatClassID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Seats] (
    [SeatID] int NOT NULL IDENTITY,
    [AircraftID] int NOT NULL,
    [SeatClassID] int NOT NULL,
    [SeatNumber] nvarchar(5) NOT NULL,
    [IsAvailable] bit NOT NULL DEFAULT CAST(1 AS bit),
    CONSTRAINT [PK_Seats] PRIMARY KEY ([SeatID]),
    CONSTRAINT [FK_Seats_Aircraft_AircraftID] FOREIGN KEY ([AircraftID]) REFERENCES [Aircraft] ([AircraftID]) ON DELETE CASCADE,
    CONSTRAINT [FK_Seats_SeatClasses_SeatClassID] FOREIGN KEY ([SeatClassID]) REFERENCES [SeatClasses] ([SeatClassID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Flights] (
    [FlightID] int NOT NULL IDENTITY,
    [AirlineID] int NOT NULL,
    [FlightNumber] nvarchar(10) NOT NULL,
    [AircraftID] int NOT NULL,
    [DepartureAirportID] int NOT NULL,
    [ArrivalAirportID] int NOT NULL,
    [FlightDate] date NOT NULL,
    [DepartureTime] time NOT NULL,
    [ArrivalTime] time NOT NULL,
    [DurationMinutes] int NULL,
    [Status] nvarchar(20) NULL DEFAULT N'Available',
    [BasePrice] decimal(12,2) NOT NULL,
    CONSTRAINT [PK_Flights] PRIMARY KEY ([FlightID]),
    CONSTRAINT [CK_BasePrice_Positive] CHECK ([BasePrice] > 0),
    CONSTRAINT [CK_Different_Airports] CHECK ([DepartureAirportID] <> [ArrivalAirportID]),
    CONSTRAINT [CK_Flight_Status] CHECK ([Status] IN ('Available','Full','Cancelled')),
    CONSTRAINT [FK_Flights_Aircraft_AircraftID] FOREIGN KEY ([AircraftID]) REFERENCES [Aircraft] ([AircraftID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Flights_Airlines_AirlineID] FOREIGN KEY ([AirlineID]) REFERENCES [Airlines] ([AirlineID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Flights_Airports_ArrivalAirportID] FOREIGN KEY ([ArrivalAirportID]) REFERENCES [Airports] ([AirportID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Flights_Airports_DepartureAirportID] FOREIGN KEY ([DepartureAirportID]) REFERENCES [Airports] ([AirportID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [AuditLogs] (
    [LogID] bigint NOT NULL IDENTITY,
    [UserID] uniqueidentifier NULL,
    [TableName] nvarchar(50) NOT NULL,
    [Operation] nvarchar(10) NOT NULL,
    [RecordID] nvarchar(50) NULL,
    [OldValues] nvarchar(max) NULL,
    [NewValues] nvarchar(max) NULL,
    [Timestamp] datetime NOT NULL DEFAULT (GETDATE()),
    [IPAddress] nvarchar(45) NULL,
    [UserAgent] nvarchar(255) NULL,
    CONSTRAINT [PK_AuditLogs] PRIMARY KEY ([LogID]),
    CONSTRAINT [FK_AuditLogs_Users_UserID] FOREIGN KEY ([UserID]) REFERENCES [Users] ([UserID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Bookings] (
    [BookingID] int NOT NULL IDENTITY,
    [BookingReference] nvarchar(500) NOT NULL,
    [UserID] uniqueidentifier NOT NULL,
    [BookingDate] datetime NOT NULL DEFAULT (GETDATE()),
    [ExpiredAt] datetime NULL,
    [Status] nvarchar(20) NULL DEFAULT N'Pending',
    [Currency] nchar(3) NULL DEFAULT N'VND',
    [ContactEmail] nvarchar(100) NULL,
    [ContactPhone] nvarchar(20) NULL,
    [SpecialRequests] nvarchar(500) NULL,
    [Price] decimal(12,2) NOT NULL,
    [Taxes] decimal(10,2) NULL DEFAULT 0.0,
    [Fees] decimal(10,2) NULL DEFAULT 0.0,
    CONSTRAINT [PK_Bookings] PRIMARY KEY ([BookingID]),
    CONSTRAINT [CK_Booking_Price_Positive] CHECK ([Price] > 0),
    CONSTRAINT [CK_Booking_Status] CHECK ([Status] IN ('Pending','Confirmed','Cancelled','Completed','Expired')),
    CONSTRAINT [FK_Bookings_Users_UserID] FOREIGN KEY ([UserID]) REFERENCES [Users] ([UserID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [UserRoles] (
    [UserID] uniqueidentifier NOT NULL,
    [RoleID] int NOT NULL,
    [AssignedAt] datetime2 NOT NULL DEFAULT (GETDATE()),
    [AssignedBy] uniqueidentifier NULL,
    [Note] nvarchar(255) NULL,
    CONSTRAINT [PK_UserRoles] PRIMARY KEY ([UserID], [RoleID]),
    CONSTRAINT [FK_UserRoles_Roles_RoleID] FOREIGN KEY ([RoleID]) REFERENCES [Roles] ([RoleID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_UserRoles_Users_AssignedBy] FOREIGN KEY ([AssignedBy]) REFERENCES [Users] ([UserID]),
    CONSTRAINT [FK_UserRoles_Users_UserID] FOREIGN KEY ([UserID]) REFERENCES [Users] ([UserID]) ON DELETE CASCADE
);
GO


CREATE TABLE [FlightPricing] (
    [PricingID] int NOT NULL IDENTITY,
    [FlightID] int NOT NULL,
    [SeatClassID] int NOT NULL,
    [Price] decimal(12,2) NOT NULL,
    [BookedSeats] int NOT NULL DEFAULT 0,
    [FareRuleID] int NOT NULL,
    CONSTRAINT [PK_FlightPricing] PRIMARY KEY ([PricingID]),
    CONSTRAINT [CK_Pricing_Booked_Valid] CHECK ([BookedSeats] >= 0),
    CONSTRAINT [CK_Pricing_Price_Positive] CHECK ([Price] > 0),
    CONSTRAINT [FK_FlightPricing_FareRules_FareRuleID] FOREIGN KEY ([FareRuleID]) REFERENCES [FareRules] ([FareRuleID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_FlightPricing_Flights_FlightID] FOREIGN KEY ([FlightID]) REFERENCES [Flights] ([FlightID]) ON DELETE CASCADE,
    CONSTRAINT [FK_FlightPricing_SeatClasses_SeatClassID] FOREIGN KEY ([SeatClassID]) REFERENCES [SeatClasses] ([SeatClassID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [BookingFlights] (
    [BookingFlightID] int NOT NULL IDENTITY,
    [BookingID] int NOT NULL,
    [FlightID] int NOT NULL,
    [Status] nvarchar(20) NOT NULL DEFAULT N'Booked',
    CONSTRAINT [PK_BookingFlights] PRIMARY KEY ([BookingFlightID]),
    CONSTRAINT [CK_BookingFlight_Status] CHECK ([Status] IN ('Booked','Rescheduled','Cancelled')),
    CONSTRAINT [FK_BookingFlights_Bookings_BookingID] FOREIGN KEY ([BookingID]) REFERENCES [Bookings] ([BookingID]) ON DELETE CASCADE,
    CONSTRAINT [FK_BookingFlights_Flights_FlightID] FOREIGN KEY ([FlightID]) REFERENCES [Flights] ([FlightID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [BookingPromotions] (
    [BookingPromotionID] int NOT NULL IDENTITY,
    [BookingID] int NOT NULL,
    [PromotionID] int NOT NULL,
    [DiscountAmount] decimal(10,2) NOT NULL,
    [AppliedAt] datetime NOT NULL DEFAULT (GETDATE()),
    CONSTRAINT [PK_BookingPromotions] PRIMARY KEY ([BookingPromotionID]),
    CONSTRAINT [FK_BookingPromotions_Bookings_BookingID] FOREIGN KEY ([BookingID]) REFERENCES [Bookings] ([BookingID]) ON DELETE CASCADE,
    CONSTRAINT [FK_BookingPromotions_Promotions_PromotionID] FOREIGN KEY ([PromotionID]) REFERENCES [Promotions] ([PromotionID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Notifications] (
    [NotificationID] int NOT NULL IDENTITY,
    [UserID] uniqueidentifier NOT NULL,
    [Title] nvarchar(200) NOT NULL,
    [Message] nvarchar(max) NOT NULL,
    [Type] nvarchar(20) NOT NULL,
    [Channel] nvarchar(20) NOT NULL,
    [RelatedBookingID] int NULL,
    [IsRead] bit NOT NULL DEFAULT CAST(0 AS bit),
    [SentAt] datetime NULL,
    [CreatedAt] datetime NOT NULL DEFAULT (GETDATE()),
    CONSTRAINT [PK_Notifications] PRIMARY KEY ([NotificationID]),
    CONSTRAINT [CK_Notification_Channel] CHECK ([Channel] IN ('Email','SMS','Push','In-App')),
    CONSTRAINT [CK_Notification_Type] CHECK ([Type] IN ('Booking','Payment','Flight','Promotion','System')),
    CONSTRAINT [FK_Notifications_Bookings_RelatedBookingID] FOREIGN KEY ([RelatedBookingID]) REFERENCES [Bookings] ([BookingID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Notifications_Users_UserID] FOREIGN KEY ([UserID]) REFERENCES [Users] ([UserID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Passengers] (
    [PassengerID] int NOT NULL IDENTITY,
    [BookingID] int NOT NULL,
    [PassengerType] nvarchar(10) NULL DEFAULT N'Adult',
    [Title] nvarchar(10) NULL,
    [FirstName] nvarchar(50) NOT NULL,
    [MiddleName] nvarchar(50) NULL,
    [LastName] nvarchar(50) NOT NULL,
    [DateOfBirth] date NULL,
    [Gender] nchar(1) NULL,
    [IdNumber] nvarchar(20) NULL,
    [Nationality] nvarchar(100) NULL,
    [CountryIssue] nvarchar(100) NULL,
    [ExpireDatePassport] date NULL,
    CONSTRAINT [PK_Passengers] PRIMARY KEY ([PassengerID]),
    CONSTRAINT [CK_Passenger_Gender] CHECK ([Gender] IS NULL OR [Gender] IN ('M','F','O')),
    CONSTRAINT [CK_Passenger_Type] CHECK ([PassengerType] IN ('Adult','Child','Infant')),
    CONSTRAINT [FK_Passengers_Bookings_BookingID] FOREIGN KEY ([BookingID]) REFERENCES [Bookings] ([BookingID]) ON DELETE CASCADE
);
GO


CREATE TABLE [Payments] (
    [PaymentID] int NOT NULL IDENTITY,
    [BookingID] int NOT NULL,
    [PaymentMethod] nvarchar(50) NOT NULL,
    [PaymentProvider] nvarchar(50) NULL,
    [Amount] decimal(15,2) NOT NULL,
    [Currency] nchar(3) NULL DEFAULT N'VND',
    [Status] nvarchar(20) NULL DEFAULT N'Pending',
    [TransactionID] nvarchar(100) NULL,
    [ProcessedAt] datetime NULL,
    [CompletedAt] datetime NULL,
    [RefundedAmount] decimal(15,2) NULL DEFAULT 0.0,
    CONSTRAINT [PK_Payments] PRIMARY KEY ([PaymentID]),
    CONSTRAINT [CK_Payment_Amount_Positive] CHECK ([Amount] > 0),
    CONSTRAINT [CK_Payment_Status] CHECK ([Status] IN ('Pending','Processing','Completed','Failed','Cancelled','Refunded')),
    CONSTRAINT [CK_Refund_Valid] CHECK ([RefundedAmount] >= 0 AND [RefundedAmount] <= [Amount]),
    CONSTRAINT [FK_Payments_Bookings_BookingID] FOREIGN KEY ([BookingID]) REFERENCES [Bookings] ([BookingID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [BookingServices] (
    [BookingServiceID] int NOT NULL IDENTITY,
    [BookingID] int NOT NULL,
    [BookingFlightID] int NOT NULL,
    [ServiceID] int NOT NULL,
    [PassengerID] int NULL,
    [Quantity] int NOT NULL DEFAULT 1,
    [UnitPrice] decimal(10,2) NOT NULL,
    CONSTRAINT [PK_BookingServices] PRIMARY KEY ([BookingServiceID]),
    CONSTRAINT [CK_Quantity_Positive] CHECK ([Quantity] > 0),
    CONSTRAINT [FK_BookingServices_BookingFlights_BookingFlightID] FOREIGN KEY ([BookingFlightID]) REFERENCES [BookingFlights] ([BookingFlightID]) ON DELETE CASCADE,
    CONSTRAINT [FK_BookingServices_Bookings_BookingID] FOREIGN KEY ([BookingID]) REFERENCES [Bookings] ([BookingID]),
    CONSTRAINT [FK_BookingServices_Passengers_PassengerID] FOREIGN KEY ([PassengerID]) REFERENCES [Passengers] ([PassengerID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_BookingServices_Services_ServiceID] FOREIGN KEY ([ServiceID]) REFERENCES [Services] ([ServiceID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [Tickets] (
    [TicketID] uniqueidentifier NOT NULL DEFAULT (NEWID()),
    [BookingFlightID] int NOT NULL,
    [PassengerID] int NOT NULL,
    [SeatClassID] int NOT NULL,
    [TicketNumber] nvarchar(15) NOT NULL,
    [Status] nvarchar(20) NULL DEFAULT N'Issued',
    [CheckedInAt] datetime NULL,
    [SeatNumber] nvarchar(5) NULL,
    CONSTRAINT [PK_Tickets] PRIMARY KEY ([TicketID]),
    CONSTRAINT [CK_Ticket_Status] CHECK ([Status] IN ('Issued','CheckedIn','Boarded','Cancelled','Refunded', 'Rescheduled')),
    CONSTRAINT [FK_Tickets_BookingFlights_BookingFlightID] FOREIGN KEY ([BookingFlightID]) REFERENCES [BookingFlights] ([BookingFlightID]) ON DELETE CASCADE,
    CONSTRAINT [FK_Tickets_Passengers_PassengerID] FOREIGN KEY ([PassengerID]) REFERENCES [Passengers] ([PassengerID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Tickets_SeatClasses_SeatClassID] FOREIGN KEY ([SeatClassID]) REFERENCES [SeatClasses] ([SeatClassID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [PaymentHistory] (
    [HistoryID] int NOT NULL IDENTITY,
    [PaymentID] int NOT NULL,
    [Status] nvarchar(20) NOT NULL,
    [TransactionTime] datetime NOT NULL DEFAULT (GETDATE()),
    [Note] nvarchar(255) NULL,
    CONSTRAINT [PK_PaymentHistory] PRIMARY KEY ([HistoryID]),
    CONSTRAINT [FK_PaymentHistory_Payments_PaymentID] FOREIGN KEY ([PaymentID]) REFERENCES [Payments] ([PaymentID]) ON DELETE NO ACTION
);
GO


CREATE TABLE [RescheduleRequests] (
    [RescheduleRequestID] int NOT NULL IDENTITY,
    [BookingID] int NOT NULL,
    [BookingFlightID] int NOT NULL,
    [OldFlightID] int NOT NULL,
    [NewFlightID] int NOT NULL,
    [OldDepartureDateTime] datetime NOT NULL,
    [NewDepartureDateTime] datetime NOT NULL,
    [FareDifference] decimal(15,2) NOT NULL,
    [PenaltyFee] decimal(15,2) NOT NULL,
    [TotalAmount] decimal(15,2) NOT NULL,
    [Status] nvarchar(20) NOT NULL DEFAULT N'Completed',
    [CreatedAt] datetime NOT NULL,
    [PaymentID] int NULL,
    CONSTRAINT [PK_RescheduleRequests] PRIMARY KEY ([RescheduleRequestID]),
    CONSTRAINT [CK_RescheduleRequest_Amounts_Positive] CHECK ([FareDifference] >= 0 AND [PenaltyFee] >= 0 AND [TotalAmount] >= 0),
    CONSTRAINT [FK_RescheduleRequests_BookingFlights_BookingFlightID] FOREIGN KEY ([BookingFlightID]) REFERENCES [BookingFlights] ([BookingFlightID]) ON DELETE NO ACTION,
    CONSTRAINT [FK_RescheduleRequests_Bookings_BookingID] FOREIGN KEY ([BookingID]) REFERENCES [Bookings] ([BookingID]) ON DELETE CASCADE,
    CONSTRAINT [FK_RescheduleRequests_Payments_PaymentID] FOREIGN KEY ([PaymentID]) REFERENCES [Payments] ([PaymentID]) ON DELETE SET NULL
);
GO


IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'RoleID', N'Description', N'IsActive', N'RoleName') AND [object_id] = OBJECT_ID(N'[Roles]'))
    SET IDENTITY_INSERT [Roles] ON;
INSERT INTO [Roles] ([RoleID], [Description], [IsActive], [RoleName])
VALUES (1, N'System administrator with full privileges', CAST(1 AS bit), N'Admin'),
(2, N'Registered customer role', CAST(1 AS bit), N'User');
IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'RoleID', N'Description', N'IsActive', N'RoleName') AND [object_id] = OBJECT_ID(N'[Roles]'))
    SET IDENTITY_INSERT [Roles] OFF;
GO


IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'SeatClassID', N'BaggageAllowance_KG', N'CabinBaggageAllowance_KG', N'ClassName', N'Description', N'DisplayName', N'Features', N'PriceMultiplier') AND [object_id] = OBJECT_ID(N'[SeatClasses]'))
    SET IDENTITY_INSERT [SeatClasses] ON;
INSERT INTO [SeatClasses] ([SeatClassID], [BaggageAllowance_KG], [CabinBaggageAllowance_KG], [ClassName], [Description], [DisplayName], [Features], [PriceMultiplier])
VALUES (1, 20, 7, N'Economy', N'Standard economy seating', N'Economy', NULL, 1.0),
(2, 25, 8, N'Premium Economy', N'Extra legroom and comfort compared to standard economy', N'Premium Economy', NULL, 1.25),
(3, 30, 10, N'Business', N'Business class with enhanced comfort', N'Business', NULL, 1.75),
(4, 40, 15, N'First', N'Premium first-class experience', N'First', NULL, 2.5);
IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'SeatClassID', N'BaggageAllowance_KG', N'CabinBaggageAllowance_KG', N'ClassName', N'Description', N'DisplayName', N'Features', N'PriceMultiplier') AND [object_id] = OBJECT_ID(N'[SeatClasses]'))
    SET IDENTITY_INSERT [SeatClasses] OFF;
GO


IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'UserID', N'Address', N'CityCode', N'CreatedAt', N'DateOfBirth', N'Email', N'FullName', N'Gender', N'IsActive', N'IsVerified', N'PasswordHash', N'Phone', N'UpdatedAt') AND [object_id] = OBJECT_ID(N'[Users]'))
    SET IDENTITY_INSERT [Users] ON;
INSERT INTO [Users] ([UserID], [Address], [CityCode], [CreatedAt], [DateOfBirth], [Email], [FullName], [Gender], [IsActive], [IsVerified], [PasswordHash], [Phone], [UpdatedAt])
VALUES ('d3f9a7c2-8b1e-4f3a-9c2a-7e4f9a1b2c3d', NULL, NULL, '2025-10-20T00:00:00.0000000', NULL, N'adminsystem@gmail.com', N'Admin System', NULL, CAST(1 AS bit), CAST(1 AS bit), N'$2a$11$.mwwNK.uoj79oTOJTqDFkek3nnv1BmqmD.94jV.DcPsBwxyyoe6.e', N'+84901234567', NULL);
IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'UserID', N'Address', N'CityCode', N'CreatedAt', N'DateOfBirth', N'Email', N'FullName', N'Gender', N'IsActive', N'IsVerified', N'PasswordHash', N'Phone', N'UpdatedAt') AND [object_id] = OBJECT_ID(N'[Users]'))
    SET IDENTITY_INSERT [Users] OFF;
GO


IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'RoleID', N'UserID', N'AssignedAt', N'AssignedBy', N'Note') AND [object_id] = OBJECT_ID(N'[UserRoles]'))
    SET IDENTITY_INSERT [UserRoles] ON;
INSERT INTO [UserRoles] ([RoleID], [UserID], [AssignedAt], [AssignedBy], [Note])
VALUES (1, 'd3f9a7c2-8b1e-4f3a-9c2a-7e4f9a1b2c3d', '2025-10-20T00:00:00.0000000', NULL, NULL);
IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'RoleID', N'UserID', N'AssignedAt', N'AssignedBy', N'Note') AND [object_id] = OBJECT_ID(N'[UserRoles]'))
    SET IDENTITY_INSERT [UserRoles] OFF;
GO


CREATE INDEX [IX_Aircraft_AircraftTypeID] ON [Aircraft] ([AircraftTypeID]);
GO


CREATE INDEX [IX_Aircraft_AirlineID] ON [Aircraft] ([AirlineID]);
GO


CREATE UNIQUE INDEX [IX_AircraftSeatConfig_AircraftID_SeatClassID] ON [AircraftSeatConfig] ([AircraftID], [SeatClassID]);
GO


CREATE INDEX [IX_AircraftSeatConfig_SeatClassID] ON [AircraftSeatConfig] ([SeatClassID]);
GO


CREATE INDEX [IX_Airlines_CountryCode] ON [Airlines] ([CountryCode]);
GO


CREATE UNIQUE INDEX [IX_Airlines_IATACode] ON [Airlines] ([IATACode]);
GO


CREATE INDEX [IX_Airports_CityCode] ON [Airports] ([CityCode]);
GO


CREATE UNIQUE INDEX [IX_Airports_IATACode] ON [Airports] ([IATACode]);
GO


CREATE INDEX [IX_AuditLogs_UserID] ON [AuditLogs] ([UserID]);
GO


CREATE INDEX [IX_BookingFlights_BookingID] ON [BookingFlights] ([BookingID]);
GO


CREATE INDEX [IX_BookingFlights_FlightID] ON [BookingFlights] ([FlightID]);
GO


CREATE UNIQUE INDEX [IX_BookingPromotions_BookingID_PromotionID] ON [BookingPromotions] ([BookingID], [PromotionID]);
GO


CREATE INDEX [IX_BookingPromotions_PromotionID] ON [BookingPromotions] ([PromotionID]);
GO


CREATE INDEX [IX_Bookings_Date_Status] ON [Bookings] ([BookingDate], [Status]);
GO


CREATE UNIQUE INDEX [IX_Bookings_Reference] ON [Bookings] ([BookingReference]);
GO


CREATE INDEX [IX_Bookings_User] ON [Bookings] ([UserID]);
GO


CREATE INDEX [IX_BookingServices_BookingFlightID] ON [BookingServices] ([BookingFlightID]);
GO


CREATE INDEX [IX_BookingServices_BookingID] ON [BookingServices] ([BookingID]);
GO


CREATE INDEX [IX_BookingServices_PassengerID] ON [BookingServices] ([PassengerID]);
GO


CREATE INDEX [IX_BookingServices_ServiceID] ON [BookingServices] ([ServiceID]);
GO


CREATE INDEX [IX_Cities_CountryCode] ON [Cities] ([CountryCode]);
GO


CREATE UNIQUE INDEX [IX_FareRules_FareCode] ON [FareRules] ([FareCode]);
GO


CREATE INDEX [IX_FlightPricing_FareRuleID] ON [FlightPricing] ([FareRuleID]);
GO


CREATE INDEX [IX_FlightPricing_Flight] ON [FlightPricing] ([FlightID]);
GO


CREATE UNIQUE INDEX [IX_FlightPricing_FlightID_SeatClassID] ON [FlightPricing] ([FlightID], [SeatClassID]);
GO


CREATE INDEX [IX_FlightPricing_SeatClassID] ON [FlightPricing] ([SeatClassID]);
GO


CREATE INDEX [IX_Flights_Aircraft] ON [Flights] ([AircraftID]);
GO


CREATE INDEX [IX_Flights_Airline] ON [Flights] ([AirlineID]);
GO


CREATE INDEX [IX_Flights_Airports] ON [Flights] ([DepartureAirportID], [ArrivalAirportID]);
GO


CREATE INDEX [IX_Flights_ArrivalAirportID] ON [Flights] ([ArrivalAirportID]);
GO


CREATE INDEX [IX_Flights_Date_Status] ON [Flights] ([FlightDate], [Status]);
GO


CREATE UNIQUE INDEX [IX_Flights_Number_Date] ON [Flights] ([FlightNumber], [FlightDate]);
GO


CREATE INDEX [IX_Notifications_RelatedBookingID] ON [Notifications] ([RelatedBookingID]);
GO


CREATE INDEX [IX_Notifications_User_Read] ON [Notifications] ([UserID], [IsRead]);
GO


CREATE INDEX [IX_Passengers_BookingID] ON [Passengers] ([BookingID]);
GO


CREATE INDEX [IX_PasswordResetOtp_OtpCode] ON [PasswordResetOtp] ([OtpCode]);
GO


CREATE INDEX [IX_PasswordResetOtp_UserId] ON [PasswordResetOtp] ([UserId]);
GO


CREATE INDEX [IX_PaymentHistory_PaymentID] ON [PaymentHistory] ([PaymentID]);
GO


CREATE INDEX [IX_Payments_Booking] ON [Payments] ([BookingID]);
GO


CREATE INDEX [IX_Payments_Status] ON [Payments] ([Status]);
GO


CREATE UNIQUE INDEX [IX_Permissions_PermissionName] ON [Permissions] ([PermissionName]);
GO


CREATE UNIQUE INDEX [IX_Promotions_PromoCode] ON [Promotions] ([PromoCode]);
GO


CREATE INDEX [IX_RescheduleRequests_BookingFlightID] ON [RescheduleRequests] ([BookingFlightID]);
GO


CREATE INDEX [IX_RescheduleRequests_BookingID] ON [RescheduleRequests] ([BookingID]);
GO


CREATE INDEX [IX_RescheduleRequests_PaymentID] ON [RescheduleRequests] ([PaymentID]);
GO


CREATE INDEX [IX_RolePermissions_PermissionID] ON [RolePermissions] ([PermissionID]);
GO


CREATE UNIQUE INDEX [IX_Roles_RoleName] ON [Roles] ([RoleName]);
GO


CREATE UNIQUE INDEX [IX_SeatClasses_ClassName] ON [SeatClasses] ([ClassName]);
GO


CREATE INDEX [IX_Seats_SeatClassID] ON [Seats] ([SeatClassID]);
GO


CREATE UNIQUE INDEX [UQ_Aircraft_Seat] ON [Seats] ([AircraftID], [SeatNumber]);
GO


CREATE INDEX [IX_Tickets_BookingFlight] ON [Tickets] ([BookingFlightID]);
GO


CREATE UNIQUE INDEX [IX_Tickets_Number] ON [Tickets] ([TicketNumber]);
GO


CREATE INDEX [IX_Tickets_PassengerID] ON [Tickets] ([PassengerID]);
GO


CREATE INDEX [IX_Tickets_SeatClassID] ON [Tickets] ([SeatClassID]);
GO


CREATE INDEX [IX_UserRoles_AssignedBy] ON [UserRoles] ([AssignedBy]);
GO


CREATE INDEX [IX_UserRoles_RoleID] ON [UserRoles] ([RoleID]);
GO


CREATE INDEX [IX_Users_CityCode] ON [Users] ([CityCode]);
GO


CREATE UNIQUE INDEX [IX_Users_Email] ON [Users] ([Email]);
GO


CREATE INDEX [IX_Users_IsActive] ON [Users] ([IsActive]);
GO


CREATE UNIQUE INDEX [IX_Users_Phone] ON [Users] ([Phone]) WHERE [Phone] IS NOT NULL;
GO


