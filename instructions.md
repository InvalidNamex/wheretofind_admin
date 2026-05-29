Database:
    supabase:
            url: 'https://tsoyimzzsizsrwsnwpqq.supabase.co',
            anonKey: 'sb_publishable_7wu0UUNOndphdV1htqb4Hw_hLZAqnwD',
    schema:
        district table:
            id int8
            created_at timestampz now()
            district_name text
            district_name_en text
        
        categories table:
            id int8
            created_at timestampz now()
            category_name text
            category_name_en text
            category_image text

        sub_category table:
            id int8
            created_at timestampz now()
            sub_category_name text
            category_id int8
            sub_category_en text
            sub_category_image text

        vendors table:
            id int8
            created_at timestampz now()
            business_name text
            phone_numbers text
            facebook text
            instagram text
            whatsapp text
            address text
            category_id foreign key to categories table id
            profile_photo text
            price_range int2
            open_hour time
            close_hour time
            district foreign key to district table
            latitude float8
            longitude float8
            business_name_en text
            address_en text
            notes text
            is_active bool
            url text
            
        vendor_sub_category:
            id int8
            vendor_id int8
            sub_category_id int8
            
        images table:
            id int8
            created_at timestampz
            image text
            vendor int8 foreign key

        log table:
            id int8
            created_at timestampz
            vendor foreign key to vendor id

        employee:
            created_at timestampz
            username text
            password text
            
statemanagement:
    Bloc + Cubit

theme:
    dark mode / light mode
    colors : 0xFF086302

screens:
    - splash screen with a logo in the middle in assets/logo.png
    - home screen
        here the admin will have a bottom nav bar
        1- categories, add, remove, update, view and search
        2- sub=categories, add, remove, update, view and search
        3- vendors, add, remove, update, view and search
        