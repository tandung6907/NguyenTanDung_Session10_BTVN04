use homework_ss10;
set sql_safe_updates = 0;

-- 1. thiet ke bang: pharmacy_inventory
create table pharmacy_inventory (
    inventory_id  int          auto_increment primary key,
    drug_name     varchar(255),
    batch_number  varchar(50),
    expiry_date   date,
    quantity      int
);

-- 2. chen du lieu mau
insert into pharmacy_inventory (drug_name, batch_number, expiry_date, quantity) values
('paracetamol',     'b001', '2025-06-30',  500),
('amoxicillin',     'b002', '2024-12-31',  200),
('ibuprofen',       'b003', '2026-01-15',  350),
('vitamin c',       'b004', '2025-03-20',  800),
('metformin',       'b005', '2024-11-01',  150),
('atorvastatin',    'b006', '2026-07-10',  420),
('omeprazole',      'b007', '2025-09-05',  300),
('amlodipine',      'b008', '2024-10-18',  100),
('paracetamol',     'b009', '2024-08-25',   75),
('amoxicillin',     'b010', '2026-03-12',  600);

-- 3. trien khai index - so sanh hieu nang
-- --- 3a. tao 2 index don doc lap ---
create index idx_drug_name    on pharmacy_inventory (drug_name);
create index idx_expiry_date  on pharmacy_inventory (expiry_date);

-- --- 3b. tao 1 composite index tren ca 2 cot (drug_name, expiry_date) ---
create index idx_drug_expiry  on pharmacy_inventory (drug_name, expiry_date);

-- 4. phan tich ky thuat: dung explain chung minh hieu qua
-- truy van chuan: tim kiem theo ca ten thuoc va han su dung
-- => composite index (idx_drug_expiry) se duoc su dung, chi can 1 lan quet
explain
select *
from pharmacy_inventory
where drug_name   = 'paracetamol'
  and expiry_date < '2025-12-31';

-- 5. giai thich hien tuong "vo hieu hoa" index voi like '%keyword%'
-- vi du: tim kiem voi wildcard o dau chuoi => index bi bo qua (full table scan)
explain
select *
from pharmacy_inventory
where drug_name like '%cillin%';

-- giai thich:
-- khi dung like '%keyword%', mysql khong the dung b-tree index vi khong biet
-- bat dau tim o vi tri nao trong cay chi muc. ket qua la he thong phai
-- quet toan bo bang (type = all), gay cham khi du lieu lon.
-- vi du: wildcard chi o cuoi chuoi => index van duoc su dung binh thuong
explain
select *
from pharmacy_inventory
where drug_name like 'para%';

-- 6. de xuat giai phap khac phuc tim kiem tu khoa gan dung
-- --- giai phap 1: full-text search (mysql >= 5.6) ---
-- buoc 1: tao full-text index
alter table pharmacy_inventory
    add fulltext index ft_drug_name (drug_name);

-- buoc 2: truy van voi match...against
select *
from pharmacy_inventory
where match(drug_name) against ('cillin' in boolean mode);

-- uu diem: nhanh hon like '%...%', ho tro tim kiem tu gan dung.
-- nhuoc diem: can full-text index rieng, khong ho tro cac phep so sanh
--             nhu <, >, between.


-- --- giai phap 2: toi uu lai cau truc like (neu co the) ---
-- neu chi can tim kiem theo phan dau ten thuoc, doi sang like 'keyword%'
-- de index b-tree van hoat dong binh thuong.
select *
from pharmacy_inventory
where drug_name like 'para%';


-- --- giai phap 3: them cot tim kiem chuan hoa (search token) ---
-- tao them cot drug_name_search luu ten thuoc viet thuong, bo dau,
-- roi danh index va tim kiem tren cot nay.
alter table pharmacy_inventory
    add column drug_name_search varchar(255) generated always as (lower(drug_name)) stored;

create index idx_drug_name_search on pharmacy_inventory (drug_name_search);

-- truy van sau khi chuan hoa:
select *
from pharmacy_inventory
where drug_name_search like 'para%';

-- 7. tong ket ket qua kiem thu
-- xem toan bo du lieu
select * from pharmacy_inventory order by expiry_date asc;

-- tim thuoc sap het han trong 6 thang toi theo ten thuoc + han su dung
-- => composite index idx_drug_expiry hoat dong toi uu nhat cho truy van nay
select
    drug_name,
    batch_number,
    expiry_date,
    quantity
from pharmacy_inventory
where expiry_date between curdate() and date_add(curdate(), interval 6 month)
order by expiry_date asc;