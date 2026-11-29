BidNile — NOTES.md
1. Schemas, Tables, and Relationships
Database Schemas

I divided the database into schemas based on business responsibilities:

Schema	Tables	Purpose
Membership	City, Members, Wallet	Stores member data.
Operations	Warehouse, Employee	Manages warehouses and employees.
Catalogs	Category, Item, Photos	Manages products, categories, and item photos.
Sales	Auction, Bid, Followers	Manages auctions, bids, and auction followers.



Relationship Types

1. One-to-One (1:1)

Members and Wallet: Each member has one wallet, and each wallet belongs to one member.
Members and Employee: An employee is also a registered member.

I mapped these relationships using a primary key that is also a foreign key.

2. One-to-Many (1:N)

Examples:

City → Warehouse: One city can contain multiple warehouses.
Category → Item: One category can contain multiple items.
Warehouse → Item: One warehouse can store multiple items.
Members → Item: One member can sell multiple items.
Auction → Bid: One auction can have multiple bids.

I mapped these relationships using foreign keys on the many side.

3. Many-to-Many (M:N)

Members ↔ Auctions through Bid.
Members ↔ Auctions through Followers.

I used junction tables containing foreign keys to both related entities.

4. Recursive Relationship

as cateogry code like alex 100 => 
Category → Category through ParentCategoryId.

A category can have a parent category and multiple child categories. I implemented this using a self-referencing foreign key.

5. Circular Relationship

Members → Employee → Warehouse → Members.

An employee belongs to a warehouse, while a warehouse has a manager who is a member.

This creates a circular dependency between the tables.

6. Weak Entity

Photos depends on Item.
Its composite primary key is (ItemId, Position).

A photo cannot exist independently of its item,

2. Data Types and Constraints

Why UNIQUEIDENTIFIER for Members?

I used UNIQUEIDENTIFIER because members need globally unique identifiers that are difficult to predict and can be generated independently.

Why BIGINT for Bids?

A bidding system can generate a large number of bid records. BIGINT provides a much larger range than INT.

Why FLOAT for GPS but DECIMAL for Money?

FLOAT is suitable for approximate geographical coordinates.
DECIMAL provides exact precision for financial values.

Why DATETIMEOFFSET for Auctions?

Auctions can involve users in different time zones. to match all timezones

Why use constraints?

Constraints protect data integrity:

PRIMARY KEY: Ensures unique records.
FOREIGN KEY: Maintains relationships.
UNIQUE: Prevents duplicate values.
CHECK: Validates business rules.
DEFAULT: Supplies default values.
NOT NULL: Requires a value.

I solved this by:

Creating the tables first.
Adding the foreign keys afterward using ALTER TABLE.

This allows all referenced tables to exist before creating their relationships.



6. LeetCode 238 — Product of Array Except Self
Problem

Given an integer array, return an array where each element is the product of all elements except the element at the same index.

Requirements:

O(n) time complexity.
No division operation.
Version 1: Prefix and Suffix Products

I calculate the product of all elements to the left and all elements to the right.

Then I multiply both products to get the answer.

Time Complexity: O(n).

Extra Space Complexity: O(1), excluding the output array.

Version 2: Optimized Prefix and Suffix Approach

I use the output array to store prefix products first.

Then I traverse the array backward and multiply each answer element by the corresponding suffix product.

This avoids creating separate prefix and suffix arrays.

Time Complexity: O(n).

Extra Space Complexity: O(1), excluding the output array.

Hand Trace

Input:

[1, 2, 3, 4]

First pass — Prefix Products:

Index	Prefix Product	Answer
0	1	1
1	1	1
2	2	2
3	6	6

After the first pass:

[1, 1, 2, 6]

Second pass — Suffix Products:

Index	Suffix Product	Final Answer
3	1	6
2	4	8
1	12	12
0	24	24

Final Output:

[24, 12, 8, 6]

The algorithm does not use division and runs in O(n) time.
