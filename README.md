# Blood Donor and Emergency Database Project

A MySQL database project that models a blood bank network: donors, hospitals, patients, blood stock, emergency blood requests and donations. The project includes database-user setup, table definitions, relationships, constraints, sample records, queries, a view, a trigger and a stored procedure.

## Technologies

- MySQL 8.0
- MySQL Workbench

## Project File

| File | Description |
|------|-------------|
| `blood_donor_emergency.sql` | Creates the `blood_bank` database and the `blood_admin` user, grants privileges, creates all tables, inserts sample data, and contains queries, a view, a trigger and a stored procedure. |

## Database Schema

### BLOOD_GROUP
Stores the blood group types (A+, A-, B+, B-, AB+, AB-, O+, O-).
- `group_id` - Primary key
- `group_name` - Unique

### DONOR
Stores donor information.
- `donor_id` - Primary key
- `name`, `gender`, `dob`, `phone` (unique), `email`, `city`
- `group_id` - Foreign key referencing `BLOOD_GROUP(group_id)`
- `last_donation_date`, `is_available`

### HOSPITAL
Stores hospital information.
- `hospital_id` - Primary key
- `name`, `city`, `address`, `phone`

### PATIENT
Stores patients who need blood.
- `patient_id` - Primary key
- `name`, `age`, `gender`, `phone`
- `group_id` - Foreign key referencing `BLOOD_GROUP(group_id)`
- `hospital_id` - Foreign key referencing `HOSPITAL(hospital_id)`

### BLOOD_STOCK
Stores available blood units for each hospital and blood group.
- `hospital_id`, `group_id` - Composite primary key (both are foreign keys)
- `units_available` - Cannot be negative

### BLOOD_REQUEST
Stores emergency and normal blood requests.
- `request_id` - Primary key
- `patient_id`, `hospital_id`, `group_id` - Foreign keys
- `units_needed` - Must be greater than 0
- `urgency` - Must be `Normal`, `Urgent` or `Critical`
- `status` - Must be `Pending`, `Fulfilled` or `Cancelled`
- `request_date`

### DONATION
Stores every blood donation.
- `donation_id` - Primary key
- `donor_id`, `hospital_id` - Foreign keys
- `request_id` - Optional foreign key (empty for a regular donation)
- `donation_date`, `units`

## Relationships

- One blood group can have many donors and many patients.
- One hospital can have many patients.
- One patient can make many blood requests.
- One donor can make many donations.
- One blood request can be linked to many donations (optional).
- Hospitals and blood groups are connected through `BLOOD_STOCK` (many-to-many).

## Sample Data

The script includes:
- 8 blood groups
- 4 hospitals
- 6 donors
- 3 patients
- 6 blood stock records
- 3 blood requests (Critical, Urgent and Normal)
- 4 donations

## Queries Included

1. List all donors with their blood group
2. Find eligible donors for a blood group in a city (available, and 90+ days since last donation)
3. Emergency board: pending requests, most critical first
4. Low stock alert
5. Total donations per donor (`GROUP BY`, `HAVING`)
6. Donors who have never donated (subquery)
7. Matching donors for a specific blood request
8. Blood group wise total stock across all hospitals

## Other Database Objects

- **View** `v_pending_emergency` - shows all pending requests with patient and hospital details.
- **Trigger** `trg_after_donation` - after a donation is inserted, it increases the hospital stock and updates the donor's last donation date.
- **Stored procedure** `fulfill_request(request_id)` - fulfills a request from hospital stock if enough units are available.

## Setup and Execution

1. Open MySQL Workbench and connect as a user that can create databases and users (for example `root`).
2. Open `blood_donor_emergency.sql` using **File > Open SQL Script**.
3. Click **Execute All** (the lightning icon) to run the whole script.
4. Verify the result:

```sql
USE blood_bank;
SHOW TABLES;
SELECT * FROM donor;
SELECT * FROM hospital;
SELECT * FROM patient;
SELECT * FROM blood_request;
SHOW GRANTS FOR 'blood_admin'@'localhost';
```

> **Warning:** The script starts with `DROP DATABASE IF EXISTS blood_bank;`. Running it again deletes the existing `blood_bank` database and creates it fresh.

> The user password in the script is an example for this academic project only. Do not use it in a real system.

## Constraints and Validation

- Primary keys uniquely identify every record.
- Foreign keys maintain relationships between tables.
- `UNIQUE` on blood group names and donor phone numbers.
- `CHECK` constraints on patient age, units needed and units available.
- `ENUM` fields restrict gender, urgency and status to valid values.
