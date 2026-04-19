CREATE TABLE BinarySearchTree (
    NodeID INT PRIMARY KEY,
    Value INT,
    LeftNodeID INT,
    RightNodeID INT,
    ParentNodeID INT
);

CREATE INDEX idx_Value ON BinarySearchTree (Value);
CREATE INDEX idx_LeftNodeID ON BinarySearchTree (LeftNodeID);
CREATE INDEX idx_RightNodeID ON BinarySearchTree (RightNodeID);
CREATE INDEX idx_ParentNodeID ON BinarySearchTree (ParentNodeID);

INSERT INTO BinarySearchTree (NodeID, Value, LeftNodeID, RightNodeID, ParentNodeID)
VALUES
(1, 8, NULL, NULL, NULL),
(2, 3, NULL, NULL, 1),
(3, 10, NULL, NULL, 1),
(4, 1, NULL, NULL, 2),
(5, 6, NULL, NULL, 2),
(6, 14, NULL, NULL, 3),
(7, 4, NULL, NULL, 5),
(8, 7, NULL, NULL, 5),
(9, 13, NULL, NULL, 6);

CREATE PROCEDURE InsertNode (@Value INT)
AS
BEGIN
    DECLARE @NodeID INT = (SELECT MAX(NodeID) FROM BinarySearchTree) + 1;
    INSERT INTO BinarySearchTree (NodeID, Value, LeftNodeID, RightNodeID, ParentNodeID)
    VALUES (@NodeID, @Value, NULL, NULL, NULL);
    
    DECLARE @ParentNodeID INT;
    SELECT @ParentNodeID = NodeID FROM BinarySearchTree WHERE Value < @Value ORDER BY Value DESC;
    
    IF @ParentNodeID IS NOT NULL
    BEGIN
        UPDATE BinarySearchTree SET ParentNodeID = @ParentNodeID WHERE NodeID = @NodeID;
        IF (SELECT Value FROM BinarySearchTree WHERE NodeID = @ParentNodeID) < @Value
        BEGIN
            UPDATE BinarySearchTree SET RightNodeID = @NodeID WHERE NodeID = @ParentNodeID;
        END
        ELSE
        BEGIN
            UPDATE BinarySearchTree SET LeftNodeID = @NodeID WHERE NodeID = @ParentNodeID;
        END
    END
END

CREATE PROCEDURE DeleteNode (@NodeID INT)
AS
BEGIN
    DECLARE @Value INT = (SELECT Value FROM BinarySearchTree WHERE NodeID = @NodeID);
    DECLARE @LeftNodeID INT = (SELECT LeftNodeID FROM BinarySearchTree WHERE NodeID = @NodeID);
    DECLARE @RightNodeID INT = (SELECT RightNodeID FROM BinarySearchTree WHERE NodeID = @NodeID);
    DECLARE @ParentNodeID INT = (SELECT ParentNodeID FROM BinarySearchTree WHERE NodeID = @NodeID);
    
    IF @LeftNodeID IS NULL AND @RightNodeID IS NULL
    BEGIN
        DELETE FROM BinarySearchTree WHERE NodeID = @NodeID;
    END
    ELSE IF @LeftNodeID IS NULL
    BEGIN
        UPDATE BinarySearchTree SET ParentNodeID = @ParentNodeID WHERE NodeID = @RightNodeID;
        IF (SELECT Value FROM BinarySearchTree WHERE NodeID = @ParentNodeID) < @Value
        BEGIN
            UPDATE BinarySearchTree SET RightNodeID = @RightNodeID WHERE NodeID = @ParentNodeID;
        END
        ELSE
        BEGIN
            UPDATE BinarySearchTree SET LeftNodeID = @RightNodeID WHERE NodeID = @ParentNodeID;
        END
        DELETE FROM BinarySearchTree WHERE NodeID = @NodeID;
    END
    ELSE IF @RightNodeID IS NULL
    BEGIN
        UPDATE BinarySearchTree SET ParentNodeID = @ParentNodeID WHERE NodeID = @LeftNodeID;
        IF (SELECT Value FROM BinarySearchTree WHERE NodeID = @ParentNodeID) < @Value
        BEGIN
            UPDATE BinarySearchTree SET RightNodeID = @LeftNodeID WHERE NodeID = @ParentNodeID;
        END
        ELSE
        BEGIN
            UPDATE BinarySearchTree SET LeftNodeID = @LeftNodeID WHERE NodeID = @ParentNodeID;
        END
        DELETE FROM BinarySearchTree WHERE NodeID = @NodeID;
    END
    ELSE
    BEGIN
        DECLARE @MinNodeID INT = (SELECT MIN(NodeID) FROM BinarySearchTree WHERE Value > @Value);
        DECLARE @MinValue INT = (SELECT Value FROM BinarySearchTree WHERE NodeID = @MinNodeID);
        
        UPDATE BinarySearchTree SET Value = @MinValue WHERE NodeID = @NodeID;
        EXEC DeleteNode @MinNodeID;
    END
END

EXEC InsertNode 9;
SELECT * FROM BinarySearchTree;
EXEC DeleteNode 5;
SELECT * FROM BinarySearchTree;