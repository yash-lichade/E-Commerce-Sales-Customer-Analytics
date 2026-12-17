// =====================================================================================
// POWER QUERY (M) SCRIPTS: INSTANT STAR SCHEMA IMPORT
// Project: Sales Performance & Business Intelligence Dashboard
// Folder: C:\Users\yslic\OneDrive\Desktop\Data Analytics Project 2\data\processed
// =====================================================================================

// -------------------------------------------------------------------------------------
// 1. Table: fact_sales
// How to add: In Power BI Desktop -> Transform Data -> New Source -> Blank Query 
//             -> Advanced Editor -> Paste below code -> Rename query to 'fact_sales'
// -------------------------------------------------------------------------------------
let
    Source = Csv.Document(File.Contents("C:\Users\yslic\OneDrive\Desktop\Data Analytics Project 2\data\processed\fact_sales.csv"),[Delimiter=",", Columns=16, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"row_id", Int64.Type}, 
        {"order_id", type text}, 
        {"order_date_key", Int64.Type}, 
        {"ship_date_key", Int64.Type}, 
        {"order_date", type date}, 
        {"ship_date", type date}, 
        {"customer_id", type text}, 
        {"product_id", type text}, 
        {"location_id", Int64.Type}, 
        {"ship_mode", type text}, 
        {"sales", type number}, 
        {"quantity", Int64.Type}, 
        {"discount", type number}, 
        {"profit", type number}, 
        {"cost", type number}, 
        {"shipping_days", Int64.Type}
    })
in
    #"Changed Type"


// -------------------------------------------------------------------------------------
// 2. Table: dim_customers
// -------------------------------------------------------------------------------------
let
    Source = Csv.Document(File.Contents("C:\Users\yslic\OneDrive\Desktop\Data Analytics Project 2\data\processed\dim_customers.csv"),[Delimiter=",", Columns=3, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"customer_id", type text}, 
        {"customer_name", type text}, 
        {"segment", type text}
    })
in
    #"Changed Type"


// -------------------------------------------------------------------------------------
// 3. Table: dim_products
// -------------------------------------------------------------------------------------
let
    Source = Csv.Document(File.Contents("C:\Users\yslic\OneDrive\Desktop\Data Analytics Project 2\data\processed\dim_products.csv"),[Delimiter=",", Columns=4, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"product_id", type text}, 
        {"category", type text}, 
        {"sub_category", type text}, 
        {"product_name", type text}
    })
in
    #"Changed Type"


// -------------------------------------------------------------------------------------
// 4. Table: dim_locations
// -------------------------------------------------------------------------------------
let
    Source = Csv.Document(File.Contents("C:\Users\yslic\OneDrive\Desktop\Data Analytics Project 2\data\processed\dim_locations.csv"),[Delimiter=",", Columns=6, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"location_id", Int64.Type}, 
        {"country", type text}, 
        {"city", type text}, 
        {"state", type text}, 
        {"postal_code", type text}, 
        {"region", type text}
    })
in
    #"Changed Type"


// -------------------------------------------------------------------------------------
// 5. Table: dim_date
// -------------------------------------------------------------------------------------
let
    Source = Csv.Document(File.Contents("C:\Users\yslic\OneDrive\Desktop\Data Analytics Project 2\data\processed\dim_date.csv"),[Delimiter=",", Columns=11, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"date_key", Int64.Type}, 
        {"date", type date}, 
        {"year", Int64.Type}, 
        {"quarter", Int64.Type}, 
        {"month", Int64.Type}, 
        {"month_name", type text}, 
        {"month_year", type text}, 
        {"day", Int64.Type}, 
        {"day_of_week", Int64.Type}, 
        {"day_name", type text}, 
        {"is_weekend", Int64.Type}
    })
in
    #"Changed Type"
