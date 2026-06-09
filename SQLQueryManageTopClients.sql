CREATE PROCEDURE sp_ManageTopClients
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Удаление таблицы, если она существует (для возможности перезапуска)
    IF OBJECT_ID('dbo.orders', 'U') IS NOT NULL
    BEGIN
        DROP TABLE dbo.orders;
    END

    IF OBJECT_ID('dbo.clients', 'U') IS NOT NULL
    BEGIN
        DROP TABLE dbo.clients;
    END

    IF OBJECT_ID('dbo.goods', 'U') IS NOT NULL
    BEGIN
        DROP TABLE dbo.goods;
    END


    -- 2. Создание таблиц
    CREATE TABLE clients (
        id_clients INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        name NVARCHAR(100) NOT NULL,    
    );

    CREATE TABLE goods (
        id_goods INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        name NVARCHAR(100) NOT NULL,    
    );

    CREATE TABLE orders (
        id_orders INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        id_clients INT NOT NULL,
        id_goods INT NOT NULL

        CONSTRAINT FK_Orders_Clients FOREIGN KEY (id_clients) REFERENCES dbo.clients(id_clients),
        CONSTRAINT FK_Orders_Products FOREIGN KEY (id_goods) REFERENCES dbo.goods(id_goods)

    );

    -- 3. Добавление индексов
    CREATE NONCLUSTERED INDEX IX_Orders_IDClients ON dbo.orders (id_clients);
    CREATE NONCLUSTERED INDEX IX_Orders_IDGoods ON dbo.orders (id_goods);

    -- 4. Заполнение таблиц данными
    INSERT INTO dbo.clients (name)
    VALUES 
        ('Иван'),
        ('Федор'),
        ('Степан'),
        ('Марья'),
        ('Антон'),
        ('Николай'),
        ('Петр'),
        ('Анна'),
        ('Мария'),
        ('Дмитрий');


    INSERT INTO dbo.goods (name)
    VALUES 
        ('Масло моторное'),
        ('Масло трансмиссионное'),
        ('Антифриз'),
        ('Жидкость тормозная'),
        ('Стекло лобовое'),
        ('Колодки тормозные'),
        ('Бампер'),
        ('Свеча зажигания'),
        ('Аккумулятор'),
        ('Фильтр масляный'),
        ('Фильтр воздушный');


    -- Вставка 1 000 000 случайных записей батчами (пакетами) по 50 000 для максимальной скорости
    DECLARE @TotalRows INT = 1000000;
    DECLARE @BatchCount INT = 50000;
    DECLARE @InsertedRows INT = 0;
    DECLARE @ClientsCount INT = 0;
    DECLARE @GoodsCount INT = 0;

    SELECT @ClientsCount = COUNT(*) FROM dbo.clients;
    SELECT @GoodsCount = COUNT(*) FROM dbo.goods;

    WHILE @InsertedRows < @TotalRows
    BEGIN
        INSERT INTO dbo.orders (id_clients, id_goods)
        SELECT TOP (@BatchCount)
            ABS(CHECKSUM(NEWID())) % @ClientsCount + 1 AS id_clients,
            ABS(CHECKSUM(NEWID())) % @GoodsCount + 1 AS id_goods      
        FROM master..spt_values v1, master..spt_values v2; 

        SET @InsertedRows = @InsertedRows + @@ROWCOUNT;
    END


    -- 5. Вывод списка ТОП-5 клиентов
    SELECT TOP 5
        c.name as ClientName,
        COUNT(o.id_orders) AS OrderCount
    FROM dbo.clients c
    INNER JOIN dbo.orders o ON c.id_clients = o.id_clients
    GROUP BY c.id_clients, c.name
    ORDER BY OrderCount DESC;

END
GO