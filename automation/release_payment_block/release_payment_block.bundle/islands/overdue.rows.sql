SELECT "id", "invoice_id", CAST(CASE WHEN "due_on" IS NULL THEN NULL ELSE "gross_amount_czk" - COALESCE(SUM("amount_czk"), 0) END AS DECIMAL(14, 2)) AS "open_amount"
FROM (SELECT "t5"."id", "t5"."state", "t5"."customer_id", "t5"."hold_reason", "t5"."data_day", "t5"."invoice_id", "t5"."due_on", "t5"."gross_amount_czk", "payment_allocation"."payment_id", "payment_allocation"."amount_czk"
        FROM (SELECT "t2"."id", "t2"."state", "t2"."customer_id", "t2"."hold_reason", "t2"."data_day", "t4"."invoice_id", "t4"."due_on", "t4"."gross_amount_czk"
                FROM (SELECT "t"."id", "t"."state", "t"."customer_id", "t"."hold_reason", "t0"."data_day"
                        FROM (SELECT "order_block"."id", "order_block"."sales_order_id", "order_block"."block_type", "order_block"."state", "order_block"."raised_on", "order_block"."released_at", "sales_order"."code", "sales_order"."customer_id", "sales_order"."delivery_point_id", "sales_order"."channel", "sales_order"."ordered_on", "sales_order"."requested_on", "sales_order"."source", "sales_order"."taken_by_id", "sales_order"."visit_id", "sales_order"."status", "sales_order"."hold_reason", "sales_order"."dc_id"
                                FROM "order_block"
                                    INNER JOIN "sales_order" ON "order_block"."sales_order_id" = "sales_order"."id") AS "t"
                            LEFT JOIN (SELECT MAX("day") AS "data_day"
                                FROM "stock_day") AS "t0" ON TRUE
                        WHERE "t"."block_type" = 'payment') AS "t2"
                    INNER JOIN (SELECT "id" AS "invoice_id", "customer_id", "due_on", "gross_amount_czk"
                        FROM "invoice"
                        WHERE "invoice_type" = 'invoice') AS "t4" ON "t2"."customer_id" = "t4"."customer_id") AS "t5"
            LEFT JOIN "payment_allocation" ON "t5"."invoice_id" = "payment_allocation"."invoice_id") AS "t6"
WHERE "t6"."due_on" < "t6"."data_day" OR "t6"."due_on" IS NULL
GROUP BY "id", "invoice_id", "due_on", "gross_amount_czk"
HAVING "due_on" IS NULL OR "gross_amount_czk" IS NULL OR "gross_amount_czk" - COALESCE(SUM("amount_czk"), 0) > 0
