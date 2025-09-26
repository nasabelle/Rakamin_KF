CREATE OR REPLACE TABLE kimia_farma.kf_analysis AS
WITH transaksi AS (
  SELECT
    ft.transaction_id,
    ft.date,
    kc.branch_id,
    kc.branch_name,
    kc.kota,
    kc.provinsi,
    kc.rating AS rating_cabang,
    ft.customer_name,
    ft.product_id,
    p.product_name,
    ft.price AS actual_price,
    ft.discount_percentage,

    CASE
      WHEN ft.price <= 50000 THEN 0.10
      WHEN ft.price > 50000 AND ft.price <= 100000 THEN 0.15
      WHEN ft.price > 100000 AND ft.price <= 300000 THEN 0.20
      WHEN ft.price > 300000 AND ft.price <= 500000 THEN 0.25
      WHEN ft.price > 500000 THEN 0.30
    END AS persentase_gross_laba,

    ft.rating AS rating_transaksi
  FROM kimia_farma.kf_final_transaction ft
  LEFT JOIN kimia_farma.kf_kantor_cabang kc ON ft.branch_id = kc.branch_id
  LEFT JOIN kimia_farma.kf_product p ON ft.product_id = p.product_id
)

SELECT
  *,
  -- Harga jual setelah diskon
  (actual_price * (1 - discount_percentage)) AS nett_sales,

  -- Laba setelah diskon
  ((actual_price * (1 - discount_percentage)) 
    - (actual_price * (1 - discount_percentage) * (1 - persentase_gross_laba))) AS nett_profit

FROM transaksi;
