# Concept hygiene

514 concepts — 476 er-grounded · 38 ungrounded

| Concept | Stereotype | Grade | Via | Grounding | Hop | Lands on | Open tier |
|---|---|---|---|---|---|---|---|
| cn.AboveMax | phase | er-grounded | direct | — | — | er.entity.stock_cover (← cn.StockSnapshot) | — |
| cn.AcknowledgedComplaint | phase | er-grounded | direct | — | — | er.entity.complaint (← cn.Complaint) | — |
| cn.AgreedDiscount | subkind | er-grounded | direct | — | — | er.entity.price_agreement (← cn.PriceAgreement) | — |
| cn.Area | kind | er-grounded | direct | er.entity.area | — | er.entity.area | — |
| cn.AreaManager | role | ungrounded | — | — | — | — | — |
| cn.Assignment | kind | er-grounded | direct | er.entity.assignment | — | er.entity.assignment | — |
| cn.AssignmentStarted | event | er-grounded | direct | er.entity.assignment | — | er.entity.assignment | — |
| cn.BelowMin | phase | er-grounded | direct | — | — | er.entity.stock_cover (← cn.StockSnapshot) | — |
| cn.Breakdown | subkind | er-grounded | direct | — | — | er.entity.delivery_event (← cn.DeliveryEvent) | — |
| cn.Campaign | kind | er-grounded | direct | er.entity.campaign | — | er.entity.campaign | — |
| cn.CampaignBrief | subkind | er-grounded | direct | — | — | er.entity.document (← cn.Document) | — |
| cn.Carrier | subkind | er-grounded | direct | er.entity.carrier | — | er.entity.carrier | — |
| cn.Chain | subkind | er-grounded | direct | er.entity.chain | — | er.entity.chain | — |
| cn.Channel | kind | er-grounded | direct | er.entity.sales.channel | — | er.entity.sales.channel | — |
| cn.ChannelPriceList | subkind | er-grounded | direct | — | — | er.entity.price_list_item (← cn.PriceList) | — |
| cn.ClosedPromotion | phase | er-grounded | direct | — | — | er.entity.promotion (← cn.Promotion) | — |
| cn.Competitor | kind | er-grounded | direct | er.entity.competitor | — | er.entity.competitor | — |
| cn.CompetitorNote | subkind | er-grounded | direct | — | — | er.entity.document (← cn.Document) | — |
| cn.CompetitorProduct | kind | er-grounded | direct | er.entity.competitor_product | — | er.entity.competitor_product | — |
| cn.Complaint | kind | er-grounded | direct | er.entity.complaint | — | er.entity.complaint | — |
| cn.ComplaintDocument | subkind | er-grounded | direct | — | — | er.entity.document (← cn.Document) | — |
| cn.ComplaintReceived | event | er-grounded | direct | er.entity.complaint | — | er.entity.complaint | — |
| cn.ConditionalPriceOff | subkind | er-grounded | direct | — | — | er.entity.promotion (← cn.Promotion) | — |
| cn.Consumer | subkind | ungrounded | — | — | — | — (← cn.Party) | — |
| cn.CreditPolicy | subkind | ungrounded | — | — | — | — (← cn.Policy) | — |
| cn.Customer | role | er-grounded | direct | er.entity.customer | — | er.entity.customer | — |
| cn.CustomerLifecycle | phase | er-grounded | direct | er.entity.lifecycle_phase | — | er.entity.lifecycle_phase | — |
| cn.D208CustomerBalance | kind | er-grounded | direct | er.entity.d207_customer_balance | — | er.entity.d207_customer_balance | — |
| cn.D208FifoObservation | kind | er-grounded | direct | er.entity.d207_fifo | — | er.entity.d207_fifo | — |
| cn.D208InvoiceBalance | kind | er-grounded | direct | er.entity.d207_invoice_balance | — | er.entity.d207_invoice_balance | — |
| cn.D208MetPeriodTarget | phase | er-grounded | direct | — | — | er.entity.d207_attainment (← cn.D208PromotionAttainment) | — |
| cn.D208MissedPeriodTarget | phase | er-grounded | direct | — | — | er.entity.d207_attainment (← cn.D208PromotionAttainment) | — |
| cn.D208ObservedCustomerArrears | phase | er-grounded | direct | — | — | er.entity.d207_customer_balance (← cn.D208CustomerBalance) | — |
| cn.D208OverdueAtCutoff | phase | er-grounded | direct | — | — | er.entity.d207_invoice_balance (← cn.D208InvoiceBalance) | — |
| cn.D208PriceCandidate | kind | er-grounded | direct | er.entity.d207_price_candidate | — | er.entity.d207_price_candidate | — |
| cn.D208PromotionAttainment | kind | er-grounded | direct | er.entity.d207_attainment | — | er.entity.d207_attainment | — |
| cn.D208RecordedGift | phase | er-grounded | direct | — | — | er.entity.d207_order_price (← cn.D208RecordedOrderPrice) | — |
| cn.D208RecordedOrderDiscount | kind | er-grounded | direct | er.entity.d207_order_discount | — | er.entity.d207_order_discount | — |
| cn.D208RecordedOrderPrice | kind | er-grounded | direct | er.entity.d207_order_price | — | er.entity.d207_order_price | — |
| cn.D208UnknownStock | phase | er-grounded | direct | — | — | er.entity.d207_fifo (← cn.D208FifoObservation) | — |
| cn.D208UnresolvedPrice | phase | er-grounded | direct | — | — | er.entity.d207_price_candidate (← cn.D208PriceCandidate) | — |
| cn.D209ForecastAvailable | phase | er-grounded | direct | — | — | er.entity.d206_stock_cover (← cn.D209StockCover) | — |
| cn.D209ForecastMissing | phase | er-grounded | direct | — | — | er.entity.d206_stock_cover (← cn.D209StockCover) | — |
| cn.D209ForecastZero | phase | er-grounded | direct | — | — | er.entity.d206_stock_cover (← cn.D209StockCover) | — |
| cn.D209PromotionVolume | kind | er-grounded | direct | er.entity.d206_promotion_volume | — | er.entity.d206_promotion_volume | — |
| cn.D209PromotionWeekObserved | phase | er-grounded | direct | — | — | er.entity.d206_promotion_volume (← cn.D209PromotionVolume) | — |
| cn.D209PromotionWeekPositiveBaseline | phase | er-grounded | direct | — | — | er.entity.d206_promotion_volume (← cn.D209PromotionVolume) | — |
| cn.D209PromotionWeekZeroBaseline | phase | er-grounded | direct | — | — | er.entity.d206_promotion_volume (← cn.D209PromotionVolume) | — |
| cn.D209StockAboveMax | phase | er-grounded | direct | — | — | er.entity.d206_stock_cover (← cn.D209StockCover) | — |
| cn.D209StockBelowMin | phase | er-grounded | direct | — | — | er.entity.d206_stock_cover (← cn.D209StockCover) | — |
| cn.D209StockCover | kind | er-grounded | direct | er.entity.d206_stock_cover | — | er.entity.d206_stock_cover | — |
| cn.D212BillingSchedule | kind | er-grounded | direct | er.entity.d212_billing | — | er.entity.d212_billing | — |
| cn.D212BusinessInput | kind | er-grounded | direct | er.entity.d212_inputs | — | er.entity.d212_inputs | — |
| cn.D212BusinessTerms | kind | er-grounded | direct | er.entity.d212_terms | — | er.entity.d212_terms | — |
| cn.D212CampaignBudget | kind | er-grounded | direct | er.entity.d212_budget | — | er.entity.d212_budget | — |
| cn.D212CampaignSpend | kind | er-grounded | direct | er.entity.d212_spend | — | er.entity.d212_spend | — |
| cn.D212VatObservation | kind | er-grounded | direct | er.entity.d212_vat | — | er.entity.d212_vat | — |
| cn.D214MediaPurchase | kind | er-grounded | direct | er.entity.d214_media | — | er.entity.d214_media | — |
| cn.D214ReturnSettlement | kind | er-grounded | direct | er.entity.d214_returns | — | er.entity.d214_returns | — |
| cn.DebtorCustomer | phase | ungrounded | — | — | — | — | — |
| cn.Delisting | event | er-grounded | direct | er.entity.sku | — | er.entity.sku | — |
| cn.Delivery | event | er-grounded | direct | er.entity.shipment | — | er.entity.shipment | — |
| cn.DeliveryEvent | event | er-grounded | direct | er.entity.delivery_event | — | er.entity.delivery_event | — |
| cn.DiscountPolicy | subkind | ungrounded | — | — | — | — (← cn.Policy) | — |
| cn.DispatchCase | kind | er-grounded | direct | er.entity.dispatch_case | — | er.entity.dispatch_case | — |
| cn.DispatchCaseClosed | event | er-grounded | direct | er.entity.dispatch_case | — | er.entity.dispatch_case | — |
| cn.DispatchCaseOpened | event | er-grounded | direct | er.entity.dispatch_case | — | er.entity.dispatch_case | — |
| cn.Dispatcher | role | ungrounded | — | — | — | — | — |
| cn.DisplayNotEarning | phase | ungrounded | — | — | — | — | — |
| cn.DistributionCentre | subkind | er-grounded | direct | — | — | er.entity.site (← cn.Site) | — |
| cn.Document | kind | er-grounded | direct | er.entity.document | — | er.entity.document | — |
| cn.DueInvoice | phase | ungrounded | — | — | — | — | — |
| cn.Employee | kind | er-grounded | direct | er.entity.employee | — | er.entity.employee | — |
| cn.Factory | subkind | ungrounded | — | — | — | — (← cn.Party) | — |
| cn.FactorySite | subkind | er-grounded | direct | — | — | er.entity.site (← cn.Site) | — |
| cn.FreeGoodsOther | subkind | er-grounded | direct | — | — | er.entity.promotion (← cn.Promotion) | — |
| cn.FreeGoodsSame | subkind | er-grounded | direct | — | — | er.entity.promotion (← cn.Promotion) | — |
| cn.GoodsReceipt | event | er-grounded | direct | er.entity.goods_receipt | — | er.entity.goods_receipt | — |
| cn.Headquarters | subkind | er-grounded | direct | — | — | er.entity.site (← cn.Site) | — |
| cn.HeldOrder | phase | er-grounded | direct | — | — | er.entity.sales_order (← cn.Order) | — |
| cn.HoReCa | subkind | ungrounded | — | — | — | — (← cn.Party) | — |
| cn.InStockout | phase | er-grounded | direct | er.entity.stockout | — | er.entity.stockout | — |
| cn.IndependentStore | subkind | ungrounded | — | — | — | — (← cn.Party) | — |
| cn.IndividualPrice | subkind | er-grounded | direct | — | — | er.entity.price_agreement (← cn.PriceAgreement) | — |
| cn.Invoice | kind | er-grounded | direct | er.entity.invoice | — | er.entity.invoice | — |
| cn.InvoiceMaturityPassed | phase | er-grounded | direct | — | — | er.entity.invoice (← cn.Invoice) | — |
| cn.InvoicedOrder | phase | er-grounded | direct | — | — | er.entity.sales_order (← cn.Order) | — |
| cn.IssuedInvoice | phase | ungrounded | — | — | — | — | — |
| cn.KeyAccountManager | role | ungrounded | — | — | — | — | — |
| cn.LapsedCustomer | phase | ungrounded | — | — | — | — | — |
| cn.Late | subkind | er-grounded | direct | — | — | er.entity.delivery_event (← cn.DeliveryEvent) | — |
| cn.LateRoute | phase | ungrounded | — | — | — | — | — |
| cn.Launch | event | er-grounded | direct | er.entity.sku | — | er.entity.sku | — |
| cn.LifecycleEpisode | kind | er-grounded | direct | er.entity.lifecycle_phase | — | er.entity.lifecycle_phase | — |
| cn.LifecycleRule | subkind | er-grounded | direct | er.entity.lifecycle_rule | — | er.entity.lifecycle_rule | — |
| cn.Lost | phase | er-grounded | direct | — | — | er.entity.customer (← cn.Customer) | — |
| cn.MandatoryPromotionDue | phase | ungrounded | — | — | — | — | — |
| cn.NoShow | subkind | er-grounded | direct | — | — | er.entity.delivery_event (← cn.DeliveryEvent) | — |
| cn.Occasional | phase | er-grounded | direct | — | — | er.entity.customer (← cn.Customer) | — |
| cn.OnLoan | phase | er-grounded | direct | er.entity.pos_loan | — | er.entity.pos_loan | — |
| cn.OpenComplaint | phase | er-grounded | direct | — | — | er.entity.complaint (← cn.Complaint) | — |
| cn.OpenOrder | phase | er-grounded | direct | — | — | er.entity.sales_order (← cn.Order) | — |
| cn.Order | kind | er-grounded | direct | er.entity.sales_order | — | er.entity.sales_order | — |
| cn.OrderPlaced | event | er-grounded | direct | er.entity.sales_order | — | er.entity.sales_order | — |
| cn.OverdueInvoice | phase | ungrounded | — | — | — | — | — |
| cn.OwnShop | subkind | ungrounded | — | — | — | — (← cn.Party) | — |
| cn.OwnShopSite | subkind | er-grounded | direct | — | — | er.entity.site (← cn.Site) | — |
| cn.PaidInvoice | phase | ungrounded | — | — | — | — | — |
| cn.PartlyPaidInvoice | phase | ungrounded | — | — | — | — | — |
| cn.Party | kind | ungrounded | — | — | — | — | — |
| cn.Payment | event | er-grounded | direct | er.entity.payment | — | er.entity.payment | — |
| cn.PaymentApplication | kind | er-grounded | direct | er.entity.payment_allocation | — | er.entity.payment_allocation | — |
| cn.Placement | event | er-grounded | direct | er.entity.pos_loan | — | er.entity.pos_loan | — |
| cn.PlannedPromotion | phase | ungrounded | — | — | — | — | — |
| cn.Policy | kind | ungrounded | — | — | — | — | — |
| cn.PolicyDocument | subkind | er-grounded | direct | — | — | er.entity.document (← cn.Document) | — |
| cn.PosAsset | kind | er-grounded | direct | er.entity.pos_asset | — | er.entity.pos_asset | — |
| cn.PosLoan | kind | er-grounded | direct | er.entity.pos_loan | — | er.entity.pos_loan | — |
| cn.PosPolicy | subkind | ungrounded | — | — | — | — (← cn.Policy) | — |
| cn.Potential | phase | er-grounded | direct | — | — | er.entity.customer (← cn.Customer) | — |
| cn.PriceAgreement | kind | er-grounded | direct | er.entity.price_agreement | — | er.entity.price_agreement | — |
| cn.PriceAgreementValid | phase | er-grounded | direct | — | — | er.entity.price_agreement (← cn.PriceAgreement) | — |
| cn.PriceList | kind | er-grounded | direct | er.entity.price_list_item | — | er.entity.price_list_item | — |
| cn.PriceListItemValid | phase | er-grounded | direct | — | — | er.entity.price_list_item (← cn.PriceList) | — |
| cn.PriceMemo | subkind | er-grounded | direct | — | — | er.entity.document (← cn.Document) | — |
| cn.PriceOff | subkind | er-grounded | direct | — | — | er.entity.promotion (← cn.Promotion) | — |
| cn.Product | kind | er-grounded | direct | er.entity.product | — | er.entity.product | — |
| cn.ProductAnnouncement | subkind | er-grounded | direct | — | — | er.entity.document (← cn.Document) | — |
| cn.ProductLine | kind | er-grounded | direct | er.entity.product_line | — | er.entity.product_line | — |
| cn.ProductManager | role | ungrounded | — | — | — | — | — |
| cn.Promotion | kind | er-grounded | direct | er.entity.promotion | — | er.entity.promotion | — |
| cn.PromotionSheet | subkind | er-grounded | direct | — | — | er.entity.document (← cn.Document) | — |
| cn.PromotionValid | phase | er-grounded | direct | — | — | er.entity.promotion (← cn.Promotion) | — |
| cn.PromotionWeek | kind | er-grounded | direct | er.entity.promotion_result | — | er.entity.promotion_result | — |
| cn.PromptClassified | event | er-grounded | direct | er.entity.rep_prompt | — | er.entity.rep_prompt | — |
| cn.PromptGenerated | event | er-grounded | direct | er.entity.rep_prompt | — | er.entity.rep_prompt | — |
| cn.PromptRule | subkind | er-grounded | direct | er.entity.prompt_rule | — | er.entity.prompt_rule | — |
| cn.ReceiptBatch | kind | er-grounded | direct | er.entity.goods_receipt_line | — | er.entity.goods_receipt_line | — |
| cn.RecordedAreaManagerAssignment | phase | er-grounded | direct | — | — | er.entity.employee (← cn.Employee) | — |
| cn.RecordedDispatcherAssignment | phase | er-grounded | direct | — | — | er.entity.employee (← cn.Employee) | — |
| cn.RecordedKeyAccountAssignment | phase | er-grounded | direct | — | — | er.entity.employee (← cn.Employee) | — |
| cn.RecordedProductManagerAssignment | phase | er-grounded | direct | — | — | er.entity.employee (← cn.Employee) | — |
| cn.RecordedRepAssignment | phase | er-grounded | direct | — | — | er.entity.employee (← cn.Employee) | — |
| cn.Refused | subkind | er-grounded | direct | — | — | er.entity.delivery_event (← cn.DeliveryEvent) | — |
| cn.Regular | phase | er-grounded | direct | — | — | er.entity.customer (← cn.Customer) | — |
| cn.RejectedComplaint | phase | er-grounded | direct | — | — | er.entity.complaint (← cn.Complaint) | — |
| cn.RejectedItem | phase | ungrounded | — | — | — | — | — |
| cn.ReleasedOrder | phase | er-grounded | direct | — | — | er.entity.sales_order (← cn.Order) | — |
| cn.Rep | role | ungrounded | — | — | — | — | — |
| cn.ResolvedComplaint | phase | er-grounded | direct | — | — | er.entity.complaint (← cn.Complaint) | — |
| cn.RetroBonus | subkind | er-grounded | direct | — | — | er.entity.price_agreement (← cn.PriceAgreement) | — |
| cn.ReturnPolicy | subkind | ungrounded | — | — | — | — (← cn.Policy) | — |
| cn.ReturnRequestDocument | subkind | er-grounded | direct | — | — | er.entity.document (← cn.Document) | — |
| cn.RoadClosure | subkind | er-grounded | direct | — | — | er.entity.delivery_event (← cn.DeliveryEvent) | — |
| cn.Route | kind | er-grounded | direct | er.entity.route | — | er.entity.route | — |
| cn.Rule | kind | ungrounded | — | — | — | — | — |
| cn.RunningPromotion | phase | er-grounded | direct | — | — | er.entity.promotion (← cn.Promotion) | — |
| cn.SKU | kind | er-grounded | direct | er.entity.sku | — | er.entity.sku | — |
| cn.Sale | event | er-grounded | direct | er.entity.sales | — | er.entity.sales | — |
| cn.Shipment | kind | er-grounded | direct | er.entity.shipment | — | er.entity.shipment | — |
| cn.ShippedOrder | phase | er-grounded | direct | — | — | er.entity.sales_order (← cn.Order) | — |
| cn.ShortPicked | subkind | er-grounded | direct | — | — | er.entity.delivery_event (← cn.DeliveryEvent) | — |
| cn.Site | kind | er-grounded | direct | er.entity.site | — | er.entity.site | — |
| cn.StandardPriceList | subkind | er-grounded | direct | — | — | er.entity.price_list_item (← cn.PriceList) | — |
| cn.StationShop | subkind | ungrounded | — | — | — | — (← cn.Party) | — |
| cn.StockBelowMin | phase | er-grounded | direct | — | — | er.entity.stock_cover (← cn.StockSnapshot) | — |
| cn.StockPolicy | subkind | er-grounded | direct | er.entity.stock_policy | — | er.entity.stock_policy | — |
| cn.StockSnapshot | kind | er-grounded | direct | er.entity.stock_cover | — | er.entity.stock_cover | — |
| cn.StockoutEpisode | kind | er-grounded | direct | er.entity.stockout | — | er.entity.stockout | — |
| cn.Store | kind | er-grounded | direct | er.entity.store | — | er.entity.store | — |
| cn.Supplier | role | er-grounded | direct | er.entity.supplier | — | er.entity.supplier | — |
| cn.TargetMissedPromotion | phase | ungrounded | — | — | — | — | — |
| cn.Tourplan | kind | er-grounded | direct | er.entity.tourplan | — | er.entity.tourplan | — |
| cn.UnreportedVisit | phase | er-grounded | direct | — | — | er.entity.visit (← cn.Visit) | — |
| cn.UnsuppliedItem | phase | ungrounded | — | — | — | — | — |
| cn.VIP | phase | er-grounded | direct | — | — | er.entity.customer (← cn.Customer) | — |
| cn.VendingOperator | subkind | ungrounded | — | — | — | — (← cn.Party) | — |
| cn.Visit | event | er-grounded | direct | er.entity.visit | — | er.entity.visit | — |
| cn.VisitOrderObservation | kind | er-grounded | direct | er.entity.visit_order_observation | — | er.entity.visit_order_observation | — |
| cn.Weather | kind | er-grounded | direct | er.entity.weather_daily | — | er.entity.weather_daily | — |
| cn.WeatherEvent | subkind | er-grounded | direct | — | — | er.entity.delivery_event (← cn.DeliveryEvent) | — |
| cn.Wholesaler | subkind | ungrounded | — | — | — | — (← cn.Party) | — |
| cn.Withdrawal | event | er-grounded | direct | er.entity.pos_loan | — | er.entity.pos_loan | — |
| cn.agreement_discount_pct | quality | er-grounded | direct | er.entity.price_agreement.discount_pct | — | er.entity.price_agreement.discount_pct | — |
| cn.agreement_price_case | quality | er-grounded | direct | er.entity.price_agreement.price_case_czk | — | er.entity.price_agreement.price_case_czk | — |
| cn.agreement_type | quality | er-grounded | direct | er.entity.price_agreement.agreement_type | — | er.entity.price_agreement.agreement_type | — |
| cn.agreement_valid_from | quality | er-grounded | direct | er.entity.price_agreement.valid_from | — | er.entity.price_agreement.valid_from | — |
| cn.agreement_valid_to | quality | er-grounded | direct | er.entity.price_agreement.valid_to | — | er.entity.price_agreement.valid_to | — |
| cn.applicable_price | quality | ungrounded | — | — | — | — | — |
| cn.application_amount | quality | er-grounded | direct | er.entity.payment_allocation.amount_czk | — | er.entity.payment_allocation.amount_czk | — |
| cn.assignment_area_id | quality | er-grounded | direct | er.entity.assignment.area_id | — | er.entity.assignment.area_id | — |
| cn.assignment_customer_id | quality | er-grounded | direct | er.entity.assignment.customer_id | — | er.entity.assignment.customer_id | — |
| cn.assignment_employee_id | quality | er-grounded | direct | er.entity.assignment.employee_id | — | er.entity.assignment.employee_id | — |
| cn.assignment_from | quality | er-grounded | direct | er.entity.assignment.valid_from | — | er.entity.assignment.valid_from | — |
| cn.assignment_product_line_id | quality | er-grounded | direct | er.entity.assignment.product_line_id | — | er.entity.assignment.product_line_id | — |
| cn.assignment_record_id | quality | er-grounded | direct | er.entity.assignment.id | — | er.entity.assignment.id | — |
| cn.assignment_region_id | quality | er-grounded | direct | er.entity.assignment.region_id | — | er.entity.assignment.region_id | — |
| cn.assignment_site_id | quality | er-grounded | direct | er.entity.assignment.site_id | — | er.entity.assignment.site_id | — |
| cn.assignment_started_on | quality | er-grounded | direct | er.entity.assignment.valid_from | — | er.entity.assignment.valid_from | — |
| cn.assignment_to | quality | er-grounded | direct | er.entity.assignment.valid_to | — | er.entity.assignment.valid_to | — |
| cn.assignment_type | quality | er-grounded | direct | er.entity.assignment.assignment_type | — | er.entity.assignment.assignment_type | — |
| cn.campaign_valid_from | quality | er-grounded | direct | er.entity.campaign.valid_from | — | er.entity.campaign.valid_from | — |
| cn.campaign_valid_to | quality | er-grounded | direct | er.entity.campaign.valid_to | — | er.entity.campaign.valid_to | — |
| cn.complaint_received_on | quality | er-grounded | direct | er.entity.complaint.received_on | — | er.entity.complaint.received_on | — |
| cn.complaint_status | quality | er-grounded | direct | er.entity.complaint.status | — | er.entity.complaint.status | — |
| cn.d206_promotion_volume_actual_cases | quality | er-grounded | direct | er.entity.d206_promotion_volume.actual_cases | — | er.entity.d206_promotion_volume.actual_cases | — |
| cn.d206_promotion_volume_baseline_cases | quality | er-grounded | direct | er.entity.d206_promotion_volume.baseline_cases | — | er.entity.d206_promotion_volume.baseline_cases | — |
| cn.d206_promotion_volume_observed_days | quality | er-grounded | direct | er.entity.d206_promotion_volume.observed_days | — | er.entity.d206_promotion_volume.observed_days | — |
| cn.d206_promotion_volume_promotion_id | quality | er-grounded | direct | er.entity.d206_promotion_volume.promotion_id | — | er.entity.d206_promotion_volume.promotion_id | — |
| cn.d206_promotion_volume_snapshot_row_id | quality | er-grounded | direct | er.entity.d206_promotion_volume.snapshot_row_id | — | er.entity.d206_promotion_volume.snapshot_row_id | — |
| cn.d206_promotion_volume_uplift_pct | quality | er-grounded | direct | er.entity.d206_promotion_volume.uplift_pct | — | er.entity.d206_promotion_volume.uplift_pct | — |
| cn.d206_promotion_volume_week | quality | er-grounded | direct | er.entity.d206_promotion_volume.week | — | er.entity.d206_promotion_volume.week | — |
| cn.d206_promotion_volume_week_end | quality | er-grounded | direct | er.entity.d206_promotion_volume.week_end | — | er.entity.d206_promotion_volume.week_end | — |
| cn.d206_stock_cover_above_max | quality | er-grounded | direct | er.entity.d206_stock_cover.above_max | — | er.entity.d206_stock_cover.above_max | — |
| cn.d206_stock_cover_below_min | quality | er-grounded | direct | er.entity.d206_stock_cover.below_min | — | er.entity.d206_stock_cover.below_min | — |
| cn.d206_stock_cover_day | quality | er-grounded | direct | er.entity.d206_stock_cover.day | — | er.entity.d206_stock_cover.day | — |
| cn.d206_stock_cover_days_cover | quality | er-grounded | direct | er.entity.d206_stock_cover.days_cover | — | er.entity.d206_stock_cover.days_cover | — |
| cn.d206_stock_cover_dc_site_id | quality | er-grounded | direct | er.entity.d206_stock_cover.dc_site_id | — | er.entity.d206_stock_cover.dc_site_id | — |
| cn.d206_stock_cover_forecast_cases_14d | quality | er-grounded | direct | er.entity.d206_stock_cover.forecast_cases_14d | — | er.entity.d206_stock_cover.forecast_cases_14d | — |
| cn.d206_stock_cover_forecast_status | quality | er-grounded | direct | er.entity.d206_stock_cover.forecast_status | — | er.entity.d206_stock_cover.forecast_status | — |
| cn.d206_stock_cover_in_transit_cases | quality | er-grounded | direct | er.entity.d206_stock_cover.in_transit_cases | — | er.entity.d206_stock_cover.in_transit_cases | — |
| cn.d206_stock_cover_max_days | quality | er-grounded | direct | er.entity.d206_stock_cover.max_days | — | er.entity.d206_stock_cover.max_days | — |
| cn.d206_stock_cover_min_days | quality | er-grounded | direct | er.entity.d206_stock_cover.min_days | — | er.entity.d206_stock_cover.min_days | — |
| cn.d206_stock_cover_on_hand_cases | quality | er-grounded | direct | er.entity.d206_stock_cover.on_hand_cases | — | er.entity.d206_stock_cover.on_hand_cases | — |
| cn.d206_stock_cover_reserved_cases | quality | er-grounded | direct | er.entity.d206_stock_cover.reserved_cases | — | er.entity.d206_stock_cover.reserved_cases | — |
| cn.d206_stock_cover_sku_id | quality | er-grounded | direct | er.entity.d206_stock_cover.sku_id | — | er.entity.d206_stock_cover.sku_id | — |
| cn.d206_stock_cover_snapshot_row_id | quality | er-grounded | direct | er.entity.d206_stock_cover.snapshot_row_id | — | er.entity.d206_stock_cover.snapshot_row_id | — |
| cn.d207_attainment_actual_cases | quality | er-grounded | direct | er.entity.d207_attainment.actual_cases | — | er.entity.d207_attainment.actual_cases | — |
| cn.d207_attainment_attained | quality | er-grounded | direct | er.entity.d207_attainment.attained | — | er.entity.d207_attainment.attained | — |
| cn.d207_attainment_baseline_cases | quality | er-grounded | direct | er.entity.d207_attainment.baseline_cases | — | er.entity.d207_attainment.baseline_cases | — |
| cn.d207_attainment_basis | quality | er-grounded | direct | er.entity.d207_attainment.basis | — | er.entity.d207_attainment.basis | — |
| cn.d207_attainment_complete_weeks | quality | er-grounded | direct | er.entity.d207_attainment.complete_weeks | — | er.entity.d207_attainment.complete_weeks | — |
| cn.d207_attainment_duplicate_weeks | quality | er-grounded | direct | er.entity.d207_attainment.duplicate_weeks | — | er.entity.d207_attainment.duplicate_weeks | — |
| cn.d207_attainment_missing_weeks | quality | er-grounded | direct | er.entity.d207_attainment.missing_weeks | — | er.entity.d207_attainment.missing_weeks | — |
| cn.d207_attainment_observed_weeks | quality | er-grounded | direct | er.entity.d207_attainment.observed_weeks | — | er.entity.d207_attainment.observed_weeks | — |
| cn.d207_attainment_planned_weeks | quality | er-grounded | direct | er.entity.d207_attainment.planned_weeks | — | er.entity.d207_attainment.planned_weeks | — |
| cn.d207_attainment_promotion_code | quality | er-grounded | direct | er.entity.d207_attainment.promotion_code | — | er.entity.d207_attainment.promotion_code | — |
| cn.d207_attainment_promotion_id | quality | er-grounded | direct | er.entity.d207_attainment.promotion_id | — | er.entity.d207_attainment.promotion_id | — |
| cn.d207_attainment_reason | quality | er-grounded | direct | er.entity.d207_attainment.reason | — | er.entity.d207_attainment.reason | — |
| cn.d207_attainment_snapshot_row_id | quality | er-grounded | direct | er.entity.d207_attainment.snapshot_row_id | — | er.entity.d207_attainment.snapshot_row_id | — |
| cn.d207_attainment_status | quality | er-grounded | direct | er.entity.d207_attainment.status | — | er.entity.d207_attainment.status | — |
| cn.d207_attainment_target_period_weeks | quality | er-grounded | direct | er.entity.d207_attainment.target_period_weeks | — | er.entity.d207_attainment.target_period_weeks | — |
| cn.d207_attainment_target_uplift_pct | quality | er-grounded | direct | er.entity.d207_attainment.target_uplift_pct | — | er.entity.d207_attainment.target_uplift_pct | — |
| cn.d207_attainment_uplift_pct | quality | er-grounded | direct | er.entity.d207_attainment.uplift_pct | — | er.entity.d207_attainment.uplift_pct | — |
| cn.d207_attainment_valid_from | quality | er-grounded | direct | er.entity.d207_attainment.valid_from | — | er.entity.d207_attainment.valid_from | — |
| cn.d207_attainment_valid_to | quality | er-grounded | direct | er.entity.d207_attainment.valid_to | — | er.entity.d207_attainment.valid_to | — |
| cn.d207_customer_balance_as_of | quality | er-grounded | direct | er.entity.d207_customer_balance.as_of | — | er.entity.d207_customer_balance.as_of | — |
| cn.d207_customer_balance_balance_status | quality | er-grounded | direct | er.entity.d207_customer_balance.balance_status | — | er.entity.d207_customer_balance.balance_status | — |
| cn.d207_customer_balance_channel | quality | er-grounded | direct | er.entity.d207_customer_balance.channel | — | er.entity.d207_customer_balance.channel | — |
| cn.d207_customer_balance_credit_headroom | quality | er-grounded | direct | er.entity.d207_customer_balance.credit_headroom | — | er.entity.d207_customer_balance.credit_headroom | — |
| cn.d207_customer_balance_credit_limit | quality | er-grounded | direct | er.entity.d207_customer_balance.credit_limit | — | er.entity.d207_customer_balance.credit_limit | — |
| cn.d207_customer_balance_currency | quality | er-grounded | direct | er.entity.d207_customer_balance.currency | — | er.entity.d207_customer_balance.currency | — |
| cn.d207_customer_balance_customer_id | quality | er-grounded | direct | er.entity.d207_customer_balance.customer_id | — | er.entity.d207_customer_balance.customer_id | — |
| cn.d207_customer_balance_headroom_status | quality | er-grounded | direct | er.entity.d207_customer_balance.headroom_status | — | er.entity.d207_customer_balance.headroom_status | — |
| cn.d207_customer_balance_observed_credit_amount | quality | er-grounded | direct | er.entity.d207_customer_balance.observed_credit_amount | — | er.entity.d207_customer_balance.observed_credit_amount | — |
| cn.d207_customer_balance_observed_invoice_count | quality | er-grounded | direct | er.entity.d207_customer_balance.observed_invoice_count | — | er.entity.d207_customer_balance.observed_invoice_count | — |
| cn.d207_customer_balance_observed_outstanding_amount | quality | er-grounded | direct | er.entity.d207_customer_balance.observed_outstanding_amount | — | er.entity.d207_customer_balance.observed_outstanding_amount | — |
| cn.d207_customer_balance_observed_overdue_amount | quality | er-grounded | direct | er.entity.d207_customer_balance.observed_overdue_amount | — | er.entity.d207_customer_balance.observed_overdue_amount | — |
| cn.d207_customer_balance_snapshot_row_id | quality | er-grounded | direct | er.entity.d207_customer_balance.snapshot_row_id | — | er.entity.d207_customer_balance.snapshot_row_id | — |
| cn.d207_customer_balance_unknown_invoice_count | quality | er-grounded | direct | er.entity.d207_customer_balance.unknown_invoice_count | — | er.entity.d207_customer_balance.unknown_invoice_count | — |
| cn.d207_fifo_batch | quality | er-grounded | direct | er.entity.d207_fifo.batch | — | er.entity.d207_fifo.batch | — |
| cn.d207_fifo_day | quality | er-grounded | direct | er.entity.d207_fifo.day | — | er.entity.d207_fifo.day | — |
| cn.d207_fifo_dc_site_id | quality | er-grounded | direct | er.entity.d207_fifo.dc_site_id | — | er.entity.d207_fifo.dc_site_id | — |
| cn.d207_fifo_goods_receipt_line_id | quality | er-grounded | direct | er.entity.d207_fifo.goods_receipt_line_id | — | er.entity.d207_fifo.goods_receipt_line_id | — |
| cn.d207_fifo_provenance | quality | er-grounded | direct | er.entity.d207_fifo.provenance | — | er.entity.d207_fifo.provenance | — |
| cn.d207_fifo_qty_cases | quality | er-grounded | direct | er.entity.d207_fifo.qty_cases | — | er.entity.d207_fifo.qty_cases | — |
| cn.d207_fifo_sales_order_id | quality | er-grounded | direct | er.entity.d207_fifo.sales_order_id | — | er.entity.d207_fifo.sales_order_id | — |
| cn.d207_fifo_sales_order_line_id | quality | er-grounded | direct | er.entity.d207_fifo.sales_order_line_id | — | er.entity.d207_fifo.sales_order_line_id | — |
| cn.d207_fifo_shipment_id | quality | er-grounded | direct | er.entity.d207_fifo.shipment_id | — | er.entity.d207_fifo.shipment_id | — |
| cn.d207_fifo_sku_id | quality | er-grounded | direct | er.entity.d207_fifo.sku_id | — | er.entity.d207_fifo.sku_id | — |
| cn.d207_fifo_snapshot_row_id | quality | er-grounded | direct | er.entity.d207_fifo.snapshot_row_id | — | er.entity.d207_fifo.snapshot_row_id | — |
| cn.d207_fifo_stock_movement_id | quality | er-grounded | direct | er.entity.d207_fifo.stock_movement_id | — | er.entity.d207_fifo.stock_movement_id | — |
| cn.d207_invoice_balance_ageing_bucket | quality | er-grounded | direct | er.entity.d207_invoice_balance.ageing_bucket | — | er.entity.d207_invoice_balance.ageing_bucket | — |
| cn.d207_invoice_balance_allocation_date_basis | quality | er-grounded | direct | er.entity.d207_invoice_balance.allocation_date_basis | — | er.entity.d207_invoice_balance.allocation_date_basis | — |
| cn.d207_invoice_balance_as_of | quality | er-grounded | direct | er.entity.d207_invoice_balance.as_of | — | er.entity.d207_invoice_balance.as_of | — |
| cn.d207_invoice_balance_balance_status | quality | er-grounded | direct | er.entity.d207_invoice_balance.balance_status | — | er.entity.d207_invoice_balance.balance_status | — |
| cn.d207_invoice_balance_channel | quality | er-grounded | direct | er.entity.d207_invoice_balance.channel | — | er.entity.d207_invoice_balance.channel | — |
| cn.d207_invoice_balance_currency | quality | er-grounded | direct | er.entity.d207_invoice_balance.currency | — | er.entity.d207_invoice_balance.currency | — |
| cn.d207_invoice_balance_customer_id | quality | er-grounded | direct | er.entity.d207_invoice_balance.customer_id | — | er.entity.d207_invoice_balance.customer_id | — |
| cn.d207_invoice_balance_due_on | quality | er-grounded | direct | er.entity.d207_invoice_balance.due_on | — | er.entity.d207_invoice_balance.due_on | — |
| cn.d207_invoice_balance_gross_amount | quality | er-grounded | direct | er.entity.d207_invoice_balance.gross_amount | — | er.entity.d207_invoice_balance.gross_amount | — |
| cn.d207_invoice_balance_invoice_id | quality | er-grounded | direct | er.entity.d207_invoice_balance.invoice_id | — | er.entity.d207_invoice_balance.invoice_id | — |
| cn.d207_invoice_balance_invoice_no | quality | er-grounded | direct | er.entity.d207_invoice_balance.invoice_no | — | er.entity.d207_invoice_balance.invoice_no | — |
| cn.d207_invoice_balance_issued_on | quality | er-grounded | direct | er.entity.d207_invoice_balance.issued_on | — | er.entity.d207_invoice_balance.issued_on | — |
| cn.d207_invoice_balance_kind | quality | er-grounded | direct | er.entity.d207_invoice_balance.kind | — | er.entity.d207_invoice_balance.kind | — |
| cn.d207_invoice_balance_outstanding_amount | quality | er-grounded | direct | er.entity.d207_invoice_balance.outstanding_amount | — | er.entity.d207_invoice_balance.outstanding_amount | — |
| cn.d207_invoice_balance_overdue_amount | quality | er-grounded | direct | er.entity.d207_invoice_balance.overdue_amount | — | er.entity.d207_invoice_balance.overdue_amount | — |
| cn.d207_invoice_balance_overdue_days | quality | er-grounded | direct | er.entity.d207_invoice_balance.overdue_days | — | er.entity.d207_invoice_balance.overdue_days | — |
| cn.d207_invoice_balance_paid_amount | quality | er-grounded | direct | er.entity.d207_invoice_balance.paid_amount | — | er.entity.d207_invoice_balance.paid_amount | — |
| cn.d207_invoice_balance_snapshot_row_id | quality | er-grounded | direct | er.entity.d207_invoice_balance.snapshot_row_id | — | er.entity.d207_invoice_balance.snapshot_row_id | — |
| cn.d207_order_discount_amount_case | quality | er-grounded | direct | er.entity.d207_order_discount.amount_case | — | er.entity.d207_order_discount.amount_case | — |
| cn.d207_order_discount_amount_line | quality | er-grounded | direct | er.entity.d207_order_discount.amount_line | — | er.entity.d207_order_discount.amount_line | — |
| cn.d207_order_discount_budget | quality | er-grounded | direct | er.entity.d207_order_discount.budget | — | er.entity.d207_order_discount.budget | — |
| cn.d207_order_discount_code | quality | er-grounded | direct | er.entity.d207_order_discount.code | — | er.entity.d207_order_discount.code | — |
| cn.d207_order_discount_kind | quality | er-grounded | direct | er.entity.d207_order_discount.kind | — | er.entity.d207_order_discount.kind | — |
| cn.d207_order_discount_line_no | quality | er-grounded | direct | er.entity.d207_order_discount.line_no | — | er.entity.d207_order_discount.line_no | — |
| cn.d207_order_discount_pct | quality | er-grounded | direct | er.entity.d207_order_discount.pct | — | er.entity.d207_order_discount.pct | — |
| cn.d207_order_discount_price_agreement_id | quality | er-grounded | direct | er.entity.d207_order_discount.price_agreement_id | — | er.entity.d207_order_discount.price_agreement_id | — |
| cn.d207_order_discount_promotion_id | quality | er-grounded | direct | er.entity.d207_order_discount.promotion_id | — | er.entity.d207_order_discount.promotion_id | — |
| cn.d207_order_discount_sales_order_id | quality | er-grounded | direct | er.entity.d207_order_discount.sales_order_id | — | er.entity.d207_order_discount.sales_order_id | — |
| cn.d207_order_discount_sales_order_line_id | quality | er-grounded | direct | er.entity.d207_order_discount.sales_order_line_id | — | er.entity.d207_order_discount.sales_order_line_id | — |
| cn.d207_order_discount_seq | quality | er-grounded | direct | er.entity.d207_order_discount.seq | — | er.entity.d207_order_discount.seq | — |
| cn.d207_order_discount_snapshot_row_id | quality | er-grounded | direct | er.entity.d207_order_discount.snapshot_row_id | — | er.entity.d207_order_discount.snapshot_row_id | — |
| cn.d207_order_price_channel | quality | er-grounded | direct | er.entity.d207_order_price.channel | — | er.entity.d207_order_price.channel | — |
| cn.d207_order_price_context_status | quality | er-grounded | direct | er.entity.d207_order_price.context_status | — | er.entity.d207_order_price.context_status | — |
| cn.d207_order_price_customer_id | quality | er-grounded | direct | er.entity.d207_order_price.customer_id | — | er.entity.d207_order_price.customer_id | — |
| cn.d207_order_price_discount_total | quality | er-grounded | direct | er.entity.d207_order_price.discount_total | — | er.entity.d207_order_price.discount_total | — |
| cn.d207_order_price_discount_total_case | quality | er-grounded | direct | er.entity.d207_order_price.discount_total_case | — | er.entity.d207_order_price.discount_total_case | — |
| cn.d207_order_price_invoice_price_case | quality | er-grounded | direct | er.entity.d207_order_price.invoice_price_case | — | er.entity.d207_order_price.invoice_price_case | — |
| cn.d207_order_price_is_free_goods | quality | er-grounded | direct | er.entity.d207_order_price.is_free_goods | — | er.entity.d207_order_price.is_free_goods | — |
| cn.d207_order_price_line_no | quality | er-grounded | direct | er.entity.d207_order_price.line_no | — | er.entity.d207_order_price.line_no | — |
| cn.d207_order_price_list_price_case | quality | er-grounded | direct | er.entity.d207_order_price.list_price_case | — | er.entity.d207_order_price.list_price_case | — |
| cn.d207_order_price_ordered_on | quality | er-grounded | direct | er.entity.d207_order_price.ordered_on | — | er.entity.d207_order_price.ordered_on | — |
| cn.d207_order_price_price_basis | quality | er-grounded | direct | er.entity.d207_order_price.price_basis | — | er.entity.d207_order_price.price_basis | — |
| cn.d207_order_price_qty_cases | quality | er-grounded | direct | er.entity.d207_order_price.qty_cases | — | er.entity.d207_order_price.qty_cases | — |
| cn.d207_order_price_qty_pieces | quality | er-grounded | direct | er.entity.d207_order_price.qty_pieces | — | er.entity.d207_order_price.qty_pieces | — |
| cn.d207_order_price_sales_order_id | quality | er-grounded | direct | er.entity.d207_order_price.sales_order_id | — | er.entity.d207_order_price.sales_order_id | — |
| cn.d207_order_price_sales_order_line_id | quality | er-grounded | direct | er.entity.d207_order_price.sales_order_line_id | — | er.entity.d207_order_price.sales_order_line_id | — |
| cn.d207_order_price_sku_id | quality | er-grounded | direct | er.entity.d207_order_price.sku_id | — | er.entity.d207_order_price.sku_id | — |
| cn.d207_order_price_snapshot_row_id | quality | er-grounded | direct | er.entity.d207_order_price.snapshot_row_id | — | er.entity.d207_order_price.snapshot_row_id | — |
| cn.d207_order_price_vat_rate | quality | er-grounded | direct | er.entity.d207_order_price.vat_rate | — | er.entity.d207_order_price.vat_rate | — |
| cn.d207_price_candidate_agreement_ids | quality | er-grounded | direct | er.entity.d207_price_candidate.agreement_ids | — | er.entity.d207_price_candidate.agreement_ids | — |
| cn.d207_price_candidate_candidate_basis | quality | er-grounded | direct | er.entity.d207_price_candidate.candidate_basis | — | er.entity.d207_price_candidate.candidate_basis | — |
| cn.d207_price_candidate_candidate_price_case | quality | er-grounded | direct | er.entity.d207_price_candidate.candidate_price_case | — | er.entity.d207_price_candidate.candidate_price_case | — |
| cn.d207_price_candidate_channel | quality | er-grounded | direct | er.entity.d207_price_candidate.channel | — | er.entity.d207_price_candidate.channel | — |
| cn.d207_price_candidate_channel_basis | quality | er-grounded | direct | er.entity.d207_price_candidate.channel_basis | — | er.entity.d207_price_candidate.channel_basis | — |
| cn.d207_price_candidate_channel_list_ids | quality | er-grounded | direct | er.entity.d207_price_candidate.channel_list_ids | — | er.entity.d207_price_candidate.channel_list_ids | — |
| cn.d207_price_candidate_channel_price_case | quality | er-grounded | direct | er.entity.d207_price_candidate.channel_price_case | — | er.entity.d207_price_candidate.channel_price_case | — |
| cn.d207_price_candidate_channel_price_piece | quality | er-grounded | direct | er.entity.d207_price_candidate.channel_price_piece | — | er.entity.d207_price_candidate.channel_price_piece | — |
| cn.d207_price_candidate_customer_id | quality | er-grounded | direct | er.entity.d207_price_candidate.customer_id | — | er.entity.d207_price_candidate.customer_id | — |
| cn.d207_price_candidate_ordered_on | quality | er-grounded | direct | er.entity.d207_price_candidate.ordered_on | — | er.entity.d207_price_candidate.ordered_on | — |
| cn.d207_price_candidate_product_line_id | quality | er-grounded | direct | er.entity.d207_price_candidate.product_line_id | — | er.entity.d207_price_candidate.product_line_id | — |
| cn.d207_price_candidate_promotion_ids | quality | er-grounded | direct | er.entity.d207_price_candidate.promotion_ids | — | er.entity.d207_price_candidate.promotion_ids | — |
| cn.d207_price_candidate_reasons | quality | er-grounded | direct | er.entity.d207_price_candidate.reasons | — | er.entity.d207_price_candidate.reasons | — |
| cn.d207_price_candidate_sales_order_id | quality | er-grounded | direct | er.entity.d207_price_candidate.sales_order_id | — | er.entity.d207_price_candidate.sales_order_id | — |
| cn.d207_price_candidate_sales_order_line_id | quality | er-grounded | direct | er.entity.d207_price_candidate.sales_order_line_id | — | er.entity.d207_price_candidate.sales_order_line_id | — |
| cn.d207_price_candidate_sku_id | quality | er-grounded | direct | er.entity.d207_price_candidate.sku_id | — | er.entity.d207_price_candidate.sku_id | — |
| cn.d207_price_candidate_snapshot_row_id | quality | er-grounded | direct | er.entity.d207_price_candidate.snapshot_row_id | — | er.entity.d207_price_candidate.snapshot_row_id | — |
| cn.d207_price_candidate_standard_basis | quality | er-grounded | direct | er.entity.d207_price_candidate.standard_basis | — | er.entity.d207_price_candidate.standard_basis | — |
| cn.d207_price_candidate_standard_list_ids | quality | er-grounded | direct | er.entity.d207_price_candidate.standard_list_ids | — | er.entity.d207_price_candidate.standard_list_ids | — |
| cn.d207_price_candidate_standard_price_case | quality | er-grounded | direct | er.entity.d207_price_candidate.standard_price_case | — | er.entity.d207_price_candidate.standard_price_case | — |
| cn.d207_price_candidate_standard_price_piece | quality | er-grounded | direct | er.entity.d207_price_candidate.standard_price_piece | — | er.entity.d207_price_candidate.standard_price_piece | — |
| cn.d207_price_candidate_status | quality | er-grounded | direct | er.entity.d207_price_candidate.status | — | er.entity.d207_price_candidate.status | — |
| cn.d212_billing_billing_month | quality | er-grounded | direct | er.entity.d212_billing.billing_month | — | er.entity.d212_billing.billing_month | — |
| cn.d212_billing_carried | quality | er-grounded | direct | er.entity.d212_billing.carried | — | er.entity.d212_billing.carried | — |
| cn.d212_billing_channel | quality | er-grounded | direct | er.entity.d212_billing.channel | — | er.entity.d212_billing.channel | — |
| cn.d212_billing_customer_id | quality | er-grounded | direct | er.entity.d212_billing.customer_id | — | er.entity.d212_billing.customer_id | — |
| cn.d212_billing_delivered_on | quality | er-grounded | direct | er.entity.d212_billing.delivered_on | — | er.entity.d212_billing.delivered_on | — |
| cn.d212_billing_sales_order_id | quality | er-grounded | direct | er.entity.d212_billing.sales_order_id | — | er.entity.d212_billing.sales_order_id | — |
| cn.d212_billing_scheduled_issue_on | quality | er-grounded | direct | er.entity.d212_billing.scheduled_issue_on | — | er.entity.d212_billing.scheduled_issue_on | — |
| cn.d212_billing_shipment_id | quality | er-grounded | direct | er.entity.d212_billing.shipment_id | — | er.entity.d212_billing.shipment_id | — |
| cn.d212_billing_snapshot_row_id | quality | er-grounded | direct | er.entity.d212_billing.snapshot_row_id | — | er.entity.d212_billing.snapshot_row_id | — |
| cn.d212_billing_status | quality | er-grounded | direct | er.entity.d212_billing.status | — | er.entity.d212_billing.status | — |
| cn.d212_budget_budget | quality | er-grounded | direct | er.entity.d212_budget.budget | — | er.entity.d212_budget.budget | — |
| cn.d212_budget_campaign_id | quality | er-grounded | direct | er.entity.d212_budget.campaign_id | — | er.entity.d212_budget.campaign_id | — |
| cn.d212_budget_has_digital | quality | er-grounded | direct | er.entity.d212_budget.has_digital | — | er.entity.d212_budget.has_digital | — |
| cn.d212_budget_has_instore | quality | er-grounded | direct | er.entity.d212_budget.has_instore | — | er.entity.d212_budget.has_instore | — |
| cn.d212_budget_has_outdoor | quality | er-grounded | direct | er.entity.d212_budget.has_outdoor | — | er.entity.d212_budget.has_outdoor | — |
| cn.d212_budget_has_tv | quality | er-grounded | direct | er.entity.d212_budget.has_tv | — | er.entity.d212_budget.has_tv | — |
| cn.d212_budget_product_line_id | quality | er-grounded | direct | er.entity.d212_budget.product_line_id | — | er.entity.d212_budget.product_line_id | — |
| cn.d212_budget_snapshot_row_id | quality | er-grounded | direct | er.entity.d212_budget.snapshot_row_id | — | er.entity.d212_budget.snapshot_row_id | — |
| cn.d212_budget_valid_from | quality | er-grounded | direct | er.entity.d212_budget.valid_from | — | er.entity.d212_budget.valid_from | — |
| cn.d212_budget_valid_to | quality | er-grounded | direct | er.entity.d212_budget.valid_to | — | er.entity.d212_budget.valid_to | — |
| cn.d212_inputs_amount | quality | er-grounded | direct | er.entity.d212_inputs.amount | — | er.entity.d212_inputs.amount | — |
| cn.d212_inputs_annual_rate_pct | quality | er-grounded | direct | er.entity.d212_inputs.annual_rate_pct | — | er.entity.d212_inputs.annual_rate_pct | — |
| cn.d212_inputs_category | quality | er-grounded | direct | er.entity.d212_inputs.category | — | er.entity.d212_inputs.category | — |
| cn.d212_inputs_cost_centre_id | quality | er-grounded | direct | er.entity.d212_inputs.cost_centre_id | — | er.entity.d212_inputs.cost_centre_id | — |
| cn.d212_inputs_gl_account_id | quality | er-grounded | direct | er.entity.d212_inputs.gl_account_id | — | er.entity.d212_inputs.gl_account_id | — |
| cn.d212_inputs_month | quality | er-grounded | direct | er.entity.d212_inputs.month | — | er.entity.d212_inputs.month | — |
| cn.d212_inputs_snapshot_row_id | quality | er-grounded | direct | er.entity.d212_inputs.snapshot_row_id | — | er.entity.d212_inputs.snapshot_row_id | — |
| cn.d212_inputs_source | quality | er-grounded | direct | er.entity.d212_inputs.source | — | er.entity.d212_inputs.source | — |
| cn.d212_inputs_status | quality | er-grounded | direct | er.entity.d212_inputs.status | — | er.entity.d212_inputs.status | — |
| cn.d212_spend_amount | quality | er-grounded | direct | er.entity.d212_spend.amount | — | er.entity.d212_spend.amount | — |
| cn.d212_spend_ap_invoice_id | quality | er-grounded | direct | er.entity.d212_spend.ap_invoice_id | — | er.entity.d212_spend.ap_invoice_id | — |
| cn.d212_spend_campaign_cost_id | quality | er-grounded | direct | er.entity.d212_spend.campaign_cost_id | — | er.entity.d212_spend.campaign_cost_id | — |
| cn.d212_spend_campaign_id | quality | er-grounded | direct | er.entity.d212_spend.campaign_id | — | er.entity.d212_spend.campaign_id | — |
| cn.d212_spend_media | quality | er-grounded | direct | er.entity.d212_spend.media | — | er.entity.d212_spend.media | — |
| cn.d212_spend_month | quality | er-grounded | direct | er.entity.d212_spend.month | — | er.entity.d212_spend.month | — |
| cn.d212_spend_snapshot_row_id | quality | er-grounded | direct | er.entity.d212_spend.snapshot_row_id | — | er.entity.d212_spend.snapshot_row_id | — |
| cn.d212_spend_status | quality | er-grounded | direct | er.entity.d212_spend.status | — | er.entity.d212_spend.status | — |
| cn.d212_terms_chain_id | quality | er-grounded | direct | er.entity.d212_terms.chain_id | — | er.entity.d212_terms.chain_id | — |
| cn.d212_terms_customer_id | quality | er-grounded | direct | er.entity.d212_terms.customer_id | — | er.entity.d212_terms.customer_id | — |
| cn.d212_terms_discount_pct | quality | er-grounded | direct | er.entity.d212_terms.discount_pct | — | er.entity.d212_terms.discount_pct | — |
| cn.d212_terms_kind | quality | er-grounded | direct | er.entity.d212_terms.kind | — | er.entity.d212_terms.kind | — |
| cn.d212_terms_price_agreement_id | quality | er-grounded | direct | er.entity.d212_terms.price_agreement_id | — | er.entity.d212_terms.price_agreement_id | — |
| cn.d212_terms_price_case | quality | er-grounded | direct | er.entity.d212_terms.price_case | — | er.entity.d212_terms.price_case | — |
| cn.d212_terms_product_line_id | quality | er-grounded | direct | er.entity.d212_terms.product_line_id | — | er.entity.d212_terms.product_line_id | — |
| cn.d212_terms_sku_id | quality | er-grounded | direct | er.entity.d212_terms.sku_id | — | er.entity.d212_terms.sku_id | — |
| cn.d212_terms_snapshot_row_id | quality | er-grounded | direct | er.entity.d212_terms.snapshot_row_id | — | er.entity.d212_terms.snapshot_row_id | — |
| cn.d212_terms_source | quality | er-grounded | direct | er.entity.d212_terms.source | — | er.entity.d212_terms.source | — |
| cn.d212_terms_status | quality | er-grounded | direct | er.entity.d212_terms.status | — | er.entity.d212_terms.status | — |
| cn.d212_terms_valid_from | quality | er-grounded | direct | er.entity.d212_terms.valid_from | — | er.entity.d212_terms.valid_from | — |
| cn.d212_terms_valid_to | quality | er-grounded | direct | er.entity.d212_terms.valid_to | — | er.entity.d212_terms.valid_to | — |
| cn.d212_vat_customer_id | quality | er-grounded | direct | er.entity.d212_vat.customer_id | — | er.entity.d212_vat.customer_id | — |
| cn.d212_vat_invoice_id | quality | er-grounded | direct | er.entity.d212_vat.invoice_id | — | er.entity.d212_vat.invoice_id | — |
| cn.d212_vat_issue_month | quality | er-grounded | direct | er.entity.d212_vat.issue_month | — | er.entity.d212_vat.issue_month | — |
| cn.d212_vat_issued_on | quality | er-grounded | direct | er.entity.d212_vat.issued_on | — | er.entity.d212_vat.issued_on | — |
| cn.d212_vat_kind | quality | er-grounded | direct | er.entity.d212_vat.kind | — | er.entity.d212_vat.kind | — |
| cn.d212_vat_legal_entity_id | quality | er-grounded | direct | er.entity.d212_vat.legal_entity_id | — | er.entity.d212_vat.legal_entity_id | — |
| cn.d212_vat_net_amount | quality | er-grounded | direct | er.entity.d212_vat.net_amount | — | er.entity.d212_vat.net_amount | — |
| cn.d212_vat_snapshot_row_id | quality | er-grounded | direct | er.entity.d212_vat.snapshot_row_id | — | er.entity.d212_vat.snapshot_row_id | — |
| cn.d212_vat_status | quality | er-grounded | direct | er.entity.d212_vat.status | — | er.entity.d212_vat.status | — |
| cn.d212_vat_vat_amount | quality | er-grounded | direct | er.entity.d212_vat.vat_amount | — | er.entity.d212_vat.vat_amount | — |
| cn.d212_vat_vat_rate | quality | er-grounded | direct | er.entity.d212_vat.vat_rate | — | er.entity.d212_vat.vat_rate | — |
| cn.d214_media_amount | quality | er-grounded | direct | er.entity.d214_media.amount | — | er.entity.d214_media.amount | — |
| cn.d214_media_campaign_cost_id | quality | er-grounded | direct | er.entity.d214_media.campaign_cost_id | — | er.entity.d214_media.campaign_cost_id | — |
| cn.d214_media_campaign_id | quality | er-grounded | direct | er.entity.d214_media.campaign_id | — | er.entity.d214_media.campaign_id | — |
| cn.d214_media_currency | quality | er-grounded | direct | er.entity.d214_media.currency | — | er.entity.d214_media.currency | — |
| cn.d214_media_media | quality | er-grounded | direct | er.entity.d214_media.media | — | er.entity.d214_media.media | — |
| cn.d214_media_month | quality | er-grounded | direct | er.entity.d214_media.month | — | er.entity.d214_media.month | — |
| cn.d214_media_purchased_on | quality | er-grounded | direct | er.entity.d214_media.purchased_on | — | er.entity.d214_media.purchased_on | — |
| cn.d214_media_quantity | quality | er-grounded | direct | er.entity.d214_media.quantity | — | er.entity.d214_media.quantity | — |
| cn.d214_media_snapshot_row_id | quality | er-grounded | direct | er.entity.d214_media.snapshot_row_id | — | er.entity.d214_media.snapshot_row_id | — |
| cn.d214_media_source | quality | er-grounded | direct | er.entity.d214_media.source | — | er.entity.d214_media.source | — |
| cn.d214_media_unit | quality | er-grounded | direct | er.entity.d214_media.unit | — | er.entity.d214_media.unit | — |
| cn.d214_media_unit_rate | quality | er-grounded | direct | er.entity.d214_media.unit_rate | — | er.entity.d214_media.unit_rate | — |
| cn.d214_returns_credit_invoice_id | quality | er-grounded | direct | er.entity.d214_returns.credit_invoice_id | — | er.entity.d214_returns.credit_invoice_id | — |
| cn.d214_returns_credit_note_id | quality | er-grounded | direct | er.entity.d214_returns.credit_note_id | — | er.entity.d214_returns.credit_note_id | — |
| cn.d214_returns_issued_on | quality | er-grounded | direct | er.entity.d214_returns.issued_on | — | er.entity.d214_returns.issued_on | — |
| cn.d214_returns_paid_on | quality | er-grounded | direct | er.entity.d214_returns.paid_on | — | er.entity.d214_returns.paid_on | — |
| cn.d214_returns_refund_payment_id | quality | er-grounded | direct | er.entity.d214_returns.refund_payment_id | — | er.entity.d214_returns.refund_payment_id | — |
| cn.d214_returns_request_line_id | quality | er-grounded | direct | er.entity.d214_returns.request_line_id | — | er.entity.d214_returns.request_line_id | — |
| cn.d214_returns_request_number | quality | er-grounded | direct | er.entity.d214_returns.request_number | — | er.entity.d214_returns.request_number | — |
| cn.d214_returns_requested_resolution | quality | er-grounded | direct | er.entity.d214_returns.requested_resolution | — | er.entity.d214_returns.requested_resolution | — |
| cn.d214_returns_return_id | quality | er-grounded | direct | er.entity.d214_returns.return_id | — | er.entity.d214_returns.return_id | — |
| cn.d214_returns_sales_order_line_id | quality | er-grounded | direct | er.entity.d214_returns.sales_order_line_id | — | er.entity.d214_returns.sales_order_line_id | — |
| cn.d214_returns_signed_gross | quality | er-grounded | direct | er.entity.d214_returns.signed_gross | — | er.entity.d214_returns.signed_gross | — |
| cn.d214_returns_signed_refund | quality | er-grounded | direct | er.entity.d214_returns.signed_refund | — | er.entity.d214_returns.signed_refund | — |
| cn.d214_returns_snapshot_row_id | quality | er-grounded | direct | er.entity.d214_returns.snapshot_row_id | — | er.entity.d214_returns.snapshot_row_id | — |
| cn.d214_returns_source_payment_id | quality | er-grounded | direct | er.entity.d214_returns.source_payment_id | — | er.entity.d214_returns.source_payment_id | — |
| cn.d214_returns_status | quality | er-grounded | direct | er.entity.d214_returns.status | — | er.entity.d214_returns.status | — |
| cn.days_cover | quality | er-grounded | direct | er.entity.stock_cover.days_cover | — | er.entity.stock_cover.days_cover | — |
| cn.delivery_at | quality | er-grounded | direct | er.entity.shipment.delivered_at | — | er.entity.shipment.delivered_at | — |
| cn.delivery_event_at | quality | er-grounded | direct | er.entity.delivery_event.occurred_at | — | er.entity.delivery_event.occurred_at | — |
| cn.dispatch_case_from | quality | er-grounded | direct | er.entity.dispatch_case.opened_at | — | er.entity.dispatch_case.opened_at | — |
| cn.dispatch_case_to | quality | er-grounded | direct | er.entity.dispatch_case.closed_at | — | er.entity.dispatch_case.closed_at | — |
| cn.dispatch_closed_at | quality | er-grounded | direct | er.entity.dispatch_case.closed_at | — | er.entity.dispatch_case.closed_at | — |
| cn.dispatch_opened_at | quality | er-grounded | direct | er.entity.dispatch_case.opened_at | — | er.entity.dispatch_case.opened_at | — |
| cn.document_family | quality | er-grounded | direct | er.entity.document.family | — | er.entity.document.family | — |
| cn.employee_recorded_role | quality | er-grounded | direct | er.entity.employee.role | — | er.entity.employee.role | — |
| cn.event_type | quality | er-grounded | direct | er.entity.delivery_event.event_type | — | er.entity.delivery_event.event_type | — |
| cn.goods_received_on | quality | er-grounded | direct | er.entity.goods_receipt.received_on | — | er.entity.goods_receipt.received_on | — |
| cn.hit_target | quality | ungrounded | — | — | — | — | — |
| cn.invoice_due_on | quality | er-grounded | direct | er.entity.invoice.due_on | — | er.entity.invoice.due_on | — |
| cn.invoice_issued_on | quality | er-grounded | direct | er.entity.invoice.issued_on | — | er.entity.invoice.issued_on | — |
| cn.lifecycle_code | quality | er-grounded | direct | er.entity.lifecycle_phase.phase | — | er.entity.lifecycle_phase.phase | — |
| cn.lifecycle_episode_from | quality | er-grounded | direct | er.entity.lifecycle_phase.valid_from | — | er.entity.lifecycle_phase.valid_from | — |
| cn.lifecycle_episode_to | quality | er-grounded | direct | er.entity.lifecycle_phase.valid_to | — | er.entity.lifecycle_phase.valid_to | — |
| cn.lifecycle_from | quality | er-grounded | direct | er.entity.lifecycle_phase.valid_from | — | er.entity.lifecycle_phase.valid_from | — |
| cn.lifecycle_rule_from | quality | er-grounded | direct | er.entity.lifecycle_rule.valid_from | — | er.entity.lifecycle_rule.valid_from | — |
| cn.lifecycle_rule_to | quality | er-grounded | direct | er.entity.lifecycle_rule.valid_to | — | er.entity.lifecycle_rule.valid_to | — |
| cn.lifecycle_to | quality | er-grounded | direct | er.entity.lifecycle_phase.valid_to | — | er.entity.lifecycle_phase.valid_to | — |
| cn.list_channel | quality | er-grounded | direct | er.entity.price_list_item.channel | — | er.entity.price_list_item.channel | — |
| cn.list_id | quality | er-grounded | direct | er.entity.price_list_item.list_id | — | er.entity.price_list_item.list_id | — |
| cn.list_kind | quality | er-grounded | direct | er.entity.price_list_item.list_kind | — | er.entity.price_list_item.list_kind | — |
| cn.list_sku | quality | er-grounded | direct | er.entity.price_list_item.sku | — | er.entity.price_list_item.sku | — |
| cn.loan_episode_end | quality | er-grounded | direct | er.entity.pos_loan.returned_on | — | er.entity.pos_loan.returned_on | — |
| cn.loan_episode_start | quality | er-grounded | direct | er.entity.pos_loan.lent_on | — | er.entity.pos_loan.lent_on | — |
| cn.loan_return | quality | er-grounded | direct | er.entity.pos_loan.returned_on | — | er.entity.pos_loan.returned_on | — |
| cn.loan_start | quality | er-grounded | direct | er.entity.pos_loan.lent_on | — | er.entity.pos_loan.lent_on | — |
| cn.mechanic | quality | er-grounded | direct | er.entity.promotion.mechanic | — | er.entity.promotion.mechanic | — |
| cn.order_placed_on | quality | er-grounded | direct | er.entity.sales_order.ordered_on | — | er.entity.sales_order.ordered_on | — |
| cn.order_status | quality | er-grounded | direct | er.entity.sales_order.status | — | er.entity.sales_order.status | — |
| cn.outage_episode_end | quality | er-grounded | direct | er.entity.stockout.ended_on | — | er.entity.stockout.ended_on | — |
| cn.outage_episode_start | quality | er-grounded | direct | er.entity.stockout.started_on | — | er.entity.stockout.started_on | — |
| cn.outstanding_at | quality | ungrounded | — | — | — | — | — |
| cn.payment_received_on | quality | er-grounded | direct | er.entity.payment.received_on | — | er.entity.payment.received_on | — |
| cn.placed_event_on | quality | er-grounded | direct | er.entity.sales_order.ordered_on | — | er.entity.sales_order.ordered_on | — |
| cn.placement_on | quality | er-grounded | direct | er.entity.pos_loan.lent_on | — | er.entity.pos_loan.lent_on | — |
| cn.price_case | quality | er-grounded | direct | er.entity.price_list_item.price_case | — | er.entity.price_list_item.price_case | — |
| cn.price_valid_from | quality | er-grounded | direct | er.entity.price_list_item.valid_from | — | er.entity.price_list_item.valid_from | — |
| cn.price_valid_to | quality | er-grounded | direct | er.entity.price_list_item.valid_to | — | er.entity.price_list_item.valid_to | — |
| cn.promotion_discount_pct | quality | er-grounded | direct | er.entity.promotion.discount_pct | — | er.entity.promotion.discount_pct | — |
| cn.promotion_period_uplift | quality | ungrounded | — | — | — | — | — |
| cn.promotion_status | quality | er-grounded | direct | er.entity.promotion.status | — | er.entity.promotion.status | — |
| cn.promotion_target | quality | er-grounded | direct | er.entity.promotion.target_uplift_pct | — | er.entity.promotion.target_uplift_pct | — |
| cn.promotion_valid_from | quality | er-grounded | direct | er.entity.promotion.valid_from | — | er.entity.promotion.valid_from | — |
| cn.promotion_valid_to | quality | er-grounded | direct | er.entity.promotion.valid_to | — | er.entity.promotion.valid_to | — |
| cn.promotion_week | quality | er-grounded | direct | er.entity.promotion_result.week | — | er.entity.promotion_result.week | — |
| cn.promotion_week_actual | quality | er-grounded | direct | er.entity.promotion_result.actual_cases | — | er.entity.promotion_result.actual_cases | — |
| cn.promotion_week_baseline | quality | er-grounded | direct | er.entity.promotion_result.baseline_cases | — | er.entity.promotion_result.baseline_cases | — |
| cn.prompt_classified_on | quality | er-grounded | direct | er.entity.rep_prompt.classified_on | — | er.entity.rep_prompt.classified_on | — |
| cn.prompt_generated_on | quality | er-grounded | direct | er.entity.rep_prompt.generated_on | — | er.entity.rep_prompt.generated_on | — |
| cn.prompt_rule_from | quality | er-grounded | direct | er.entity.prompt_rule.valid_from | — | er.entity.prompt_rule.valid_from | — |
| cn.prompt_rule_to | quality | er-grounded | direct | er.entity.prompt_rule.valid_to | — | er.entity.prompt_rule.valid_to | — |
| cn.receipt_batch_cases | quality | er-grounded | direct | er.entity.goods_receipt_line.qty_cases | — | er.entity.goods_receipt_line.qty_cases | — |
| cn.receipt_batch_code | quality | er-grounded | direct | er.entity.goods_receipt_line.batch_code | — | er.entity.goods_receipt_line.batch_code | — |
| cn.route_departure | quality | er-grounded | direct | er.entity.route.planned_departure | — | er.entity.route.planned_departure | — |
| cn.sale_cases | quality | er-grounded | direct | er.entity.sales.cases | — | er.entity.sales.cases | — |
| cn.sale_ordered_on | quality | er-grounded | direct | er.entity.sales.ordered_on | — | er.entity.sales.ordered_on | — |
| cn.sale_pieces | quality | er-grounded | direct | er.entity.sales.pieces | — | er.entity.sales.pieces | — |
| cn.sale_recorded_delivery_on | quality | er-grounded | direct | er.entity.sales.delivered_on | — | er.entity.sales.delivered_on | — |
| cn.shipment_cases | quality | er-grounded | direct | er.entity.shipment.qty_cases | — | er.entity.shipment.qty_cases | — |
| cn.site_type | quality | er-grounded | direct | er.entity.site.site_type | — | er.entity.site.site_type | — |
| cn.sku_delist_on | quality | er-grounded | direct | er.entity.sku.delisted_on | — | er.entity.sku.delisted_on | — |
| cn.sku_launch_on | quality | er-grounded | direct | er.entity.sku.launched_on | — | er.entity.sku.launched_on | — |
| cn.snapshot_above_max | quality | er-grounded | direct | er.entity.stock_cover.above_max | — | er.entity.stock_cover.above_max | — |
| cn.snapshot_below_min | quality | er-grounded | direct | er.entity.stock_cover.below_min | — | er.entity.stock_cover.below_min | — |
| cn.snapshot_day | quality | er-grounded | direct | er.entity.stock_cover.as_of | — | er.entity.stock_cover.as_of | — |
| cn.stock_policy_from | quality | er-grounded | direct | er.entity.stock_policy.valid_from | — | er.entity.stock_policy.valid_from | — |
| cn.stock_policy_to | quality | er-grounded | direct | er.entity.stock_policy.valid_to | — | er.entity.stock_policy.valid_to | — |
| cn.stockout_end | quality | er-grounded | direct | er.entity.stockout.ended_on | — | er.entity.stockout.ended_on | — |
| cn.stockout_start | quality | er-grounded | direct | er.entity.stockout.started_on | — | er.entity.stockout.started_on | — |
| cn.tourplan_from | quality | er-grounded | direct | er.entity.tourplan.valid_from | — | er.entity.tourplan.valid_from | — |
| cn.tourplan_to | quality | er-grounded | direct | er.entity.tourplan.valid_to | — | er.entity.tourplan.valid_to | — |
| cn.visit_arrived_at | quality | er-grounded | direct | er.entity.visit.arrived_at | — | er.entity.visit.arrived_at | — |
| cn.visit_order_observation_customer_id | quality | er-grounded | direct | er.entity.visit_order_observation.customer_id | — | er.entity.visit_order_observation.customer_id | — |
| cn.visit_order_observation_day | quality | er-grounded | direct | er.entity.visit_order_observation.visit_day | — | er.entity.visit_order_observation.visit_day | — |
| cn.visit_order_observation_employee_id | quality | er-grounded | direct | er.entity.visit_order_observation.employee_id | — | er.entity.visit_order_observation.employee_id | — |
| cn.visit_order_observation_has_linked_order | quality | er-grounded | direct | er.entity.visit_order_observation.has_linked_order | — | er.entity.visit_order_observation.has_linked_order | — |
| cn.visit_order_observation_store_id | quality | er-grounded | direct | er.entity.visit_order_observation.store_id | — | er.entity.visit_order_observation.store_id | — |
| cn.visit_order_observation_visit_id | quality | er-grounded | direct | er.entity.visit_order_observation.visit_id | — | er.entity.visit_order_observation.visit_id | — |
| cn.visit_recorded | quality | er-grounded | direct | er.entity.visit.recorded | — | er.entity.visit.recorded | — |
| cn.withdrawal_on | quality | er-grounded | direct | er.entity.pos_loan.returned_on | — | er.entity.pos_loan.returned_on | — |

Open-tier relation types: cn.fifo_batch_shipment.

## Dangling groundings

None.

## Redundant term duplicates

None.

## Phase as default sense

None.

## Retired codes

None — checked once vocabulary versions register (CN-P5 S5.3).

## Definitions

- cn.AboveMax — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:40: the definition cannot render on md: `snapshot_day`, `snapshot_above_max` have no md grounding and no md element hops to their E-R landing
- cn.AcknowledgedComplaint — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:45: the definition cannot render on md: `complaint_status` has no md grounding and no md element hops to its E-R landing
- cn.AgreedDiscount — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:67: the definition cannot render on md: `agreement_type` has no md grounding and no md element hops to its E-R landing
- cn.BelowMin — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:38: the definition cannot render on md: `snapshot_day`, `snapshot_below_min` have no md grounding and no md element hops to their E-R landing
- cn.Breakdown — cn/definition-unreachable(md) (hygiene) at model/cn/events.ttrm:18: the definition cannot render on md: `event_type` has no md grounding and no md element hops to its E-R landing
- cn.CampaignBrief — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:63: the definition cannot render on md: `document_family` has no md grounding and no md element hops to its E-R landing
- cn.ChannelPriceList — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:66: the definition cannot render on md: `list_kind` has no md grounding and no md element hops to its E-R landing
- cn.ClosedPromotion — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:36: the definition cannot render on md: `promotion_status` has no md grounding and no md element hops to its E-R landing
- cn.CompetitorNote — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:64: the definition cannot render on md: `document_family` has no md grounding and no md element hops to its E-R landing
- cn.ComplaintDocument — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:58: the definition cannot render on md: `document_family` has no md grounding and no md element hops to its E-R landing
- cn.ConditionalPriceOff — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:71: the definition cannot render on md: `mechanic` has no md grounding and no md element hops to its E-R landing
- cn.D208RecordedGift — cn/definition-unreachable(md) (hygiene) at model/cn/d208-phases.ttrm:14: the definition cannot render on md: `d207_order_price_is_free_goods` has no md grounding and no md element hops to its E-R landing
- cn.DistributionCentre — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:53: the definition cannot render on md: `site_type` has no md grounding and no md element hops to its E-R landing
- cn.FactorySite — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:54: the definition cannot render on md: `site_type` has no md grounding and no md element hops to its E-R landing
- cn.FreeGoodsOther — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:73: the definition cannot render on md: `mechanic` has no md grounding and no md element hops to its E-R landing
- cn.FreeGoodsSame — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:72: the definition cannot render on md: `mechanic` has no md grounding and no md element hops to its E-R landing
- cn.Headquarters — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:56: the definition cannot render on md: `site_type` has no md grounding and no md element hops to its E-R landing
- cn.HeldOrder — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:25: the definition cannot render on md: `order_status` has no md grounding and no md element hops to its E-R landing
- cn.IndividualPrice — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:68: the definition cannot render on md: `agreement_type` has no md grounding and no md element hops to its E-R landing
- cn.InvoiceMaturityPassed — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:60: the definition cannot render on md: `invoice_issued_on`, `invoice_due_on` have no md grounding and no md element hops to their E-R landing
- cn.InvoicedOrder — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:31: the definition cannot render on md: `order_status` has no md grounding and no md element hops to its E-R landing
- cn.Late — cn/definition-unreachable(md) (hygiene) at model/cn/events.ttrm:19: the definition cannot render on md: `event_type` has no md grounding and no md element hops to its E-R landing
- cn.Lost — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:14: the definition cannot render on md: `LifecycleEpisode`, `lifecycle_code` have no md grounding and no md element hops to their E-R landing
- cn.NoShow — cn/definition-unreachable(md) (hygiene) at model/cn/events.ttrm:20: the definition cannot render on md: `event_type` has no md grounding and no md element hops to its E-R landing
- cn.Occasional — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:11: the definition cannot render on md: `LifecycleEpisode`, `lifecycle_code` have no md grounding and no md element hops to their E-R landing
- cn.OpenComplaint — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:43: the definition cannot render on md: `complaint_status` has no md grounding and no md element hops to its E-R landing
- cn.OpenOrder — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:23: the definition cannot render on md: `order_status` has no md grounding and no md element hops to its E-R landing
- cn.OwnShopSite — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:55: the definition cannot render on md: `site_type` has no md grounding and no md element hops to its E-R landing
- cn.PolicyDocument — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:62: the definition cannot render on md: `document_family` has no md grounding and no md element hops to its E-R landing
- cn.Potential — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:10: the definition cannot render on md: `LifecycleEpisode`, `lifecycle_code` have no md grounding and no md element hops to their E-R landing
- cn.PriceAgreementValid — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:66: the definition cannot render on md: `agreement_valid_from`, `agreement_valid_to` have no md grounding and no md element hops to their E-R landing
- cn.PriceListItemValid — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:54: the definition cannot render on md: `price_valid_from`, `price_valid_to` have no md grounding and no md element hops to their E-R landing
- cn.PriceMemo — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:60: the definition cannot render on md: `document_family` has no md grounding and no md element hops to its E-R landing
- cn.PriceOff — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:70: the definition cannot render on md: `mechanic` has no md grounding and no md element hops to its E-R landing
- cn.ProductAnnouncement — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:61: the definition cannot render on md: `document_family` has no md grounding and no md element hops to its E-R landing
- cn.PromotionSheet — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:59: the definition cannot render on md: `document_family` has no md grounding and no md element hops to its E-R landing
- cn.PromotionValid — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:71: the definition cannot render on md: `promotion_valid_from`, `promotion_valid_to` have no md grounding and no md element hops to their E-R landing
- cn.RecordedAreaManagerAssignment — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:83: the definition cannot render on md: `Assignment`, `assignment_type` have no md grounding and no md element hops to their E-R landing
- cn.RecordedDispatcherAssignment — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:95: the definition cannot render on md: `Assignment`, `assignment_type` have no md grounding and no md element hops to their E-R landing
- cn.RecordedKeyAccountAssignment — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:87: the definition cannot render on md: `Assignment`, `assignment_type` have no md grounding and no md element hops to their E-R landing
- cn.RecordedProductManagerAssignment — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:91: the definition cannot render on md: `Assignment`, `assignment_type` have no md grounding and no md element hops to their E-R landing
- cn.RecordedRepAssignment — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:79: the definition cannot render on md: `Assignment`, `assignment_type` have no md grounding and no md element hops to their E-R landing
- cn.Refused — cn/definition-unreachable(md) (hygiene) at model/cn/events.ttrm:22: the definition cannot render on md: `event_type` has no md grounding and no md element hops to its E-R landing
- cn.Regular — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:12: the definition cannot render on md: `LifecycleEpisode`, `lifecycle_code` have no md grounding and no md element hops to their E-R landing
- cn.RejectedComplaint — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:49: the definition cannot render on md: `complaint_status` has no md grounding and no md element hops to its E-R landing
- cn.ReleasedOrder — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:27: the definition cannot render on md: `order_status` has no md grounding and no md element hops to its E-R landing
- cn.ResolvedComplaint — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:47: the definition cannot render on md: `complaint_status` has no md grounding and no md element hops to its E-R landing
- cn.RetroBonus — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:69: the definition cannot render on md: `agreement_type` has no md grounding and no md element hops to its E-R landing
- cn.ReturnRequestDocument — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:57: the definition cannot render on md: `document_family` has no md grounding and no md element hops to its E-R landing
- cn.RoadClosure — cn/definition-unreachable(md) (hygiene) at model/cn/events.ttrm:21: the definition cannot render on md: `event_type` has no md grounding and no md element hops to its E-R landing
- cn.RunningPromotion — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:34: the definition cannot render on md: `promotion_status` has no md grounding and no md element hops to its E-R landing
- cn.ShippedOrder — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:29: the definition cannot render on md: `order_status` has no md grounding and no md element hops to its E-R landing
- cn.ShortPicked — cn/definition-unreachable(md) (hygiene) at model/cn/events.ttrm:23: the definition cannot render on md: `event_type` has no md grounding and no md element hops to its E-R landing
- cn.StandardPriceList — cn/definition-unreachable(md) (hygiene) at model/cn/kinds.ttrm:65: the definition cannot render on md: `list_kind` has no md grounding and no md element hops to its E-R landing
- cn.StockBelowMin — cn/definition-unreachable(md) (hygiene) at model/cn/recipes.ttrm:11: the definition cannot render on md: `snapshot_day`, `snapshot_below_min` have no md grounding and no md element hops to their E-R landing
- cn.UnreportedVisit — cn/definition-unreachable(md) (hygiene) at model/cn/recipes.ttrm:17: the definition cannot render on md: `visit_recorded` has no md grounding and no md element hops to its E-R landing
- cn.VIP — cn/definition-unreachable(md) (hygiene) at model/cn/phases.ttrm:13: the definition cannot render on md: `LifecycleEpisode`, `lifecycle_code` have no md grounding and no md element hops to their E-R landing
- cn.WeatherEvent — cn/definition-unreachable(md) (hygiene) at model/cn/events.ttrm:24: the definition cannot render on md: `event_type` has no md grounding and no md element hops to its E-R landing
