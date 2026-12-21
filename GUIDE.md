# Sổ tiền trọ: hướng dẫn cài đặt

App gồm 3 phần:

- **Giao diện**: các file trong thư mục này (`index.html`…), đưa lên **GitHub Pages** (miễn phí).
- **Database + đăng nhập**: **Supabase** (miễn phí). Chỉ email có trong danh sách mới đọc/sửa được số liệu.
- **Điện thoại của mẹ**: mở link bằng Chrome, cài ra màn hình chính như app.

---

## Bước 1. Tạo Supabase (khoảng 10 phút)

1. Vào **supabase.com** → **Start your project** → **Continue with GitHub**.
2. Bấm **New project**:
   - Name: `rent-tracker`
   - Database Password: bấm **Generate**, rồi lưu mật khẩu này lại (hiếm khi cần dùng).
   - Region: **Southeast Asia (Singapore)**
   - Phần **Data access** (nếu có):
     - ✅ **Enable Data API**: bật
     - ⬜ **Grant API access to new tables automatically**: để tắt (`schema.sql` tự cấp quyền đúng)
     - ✅ **Enable RLS on new tables automatically**: bật
   - Bấm **Create new project**, chờ khoảng 2 phút.
3. Menu trái → **SQL Editor** → **New query**:
   - Mở file `schema.sql`, copy toàn bộ rồi dán vào.
   - **Sửa 2 email ở cuối** thành email của mẹ và email của bạn.
   - Bấm **Run**. Thấy "Success" là xong.
4. Menu trái → **Authentication** → **Users** → **Add user** → **Create new user**:
   - Nhập email của mẹ và một mật khẩu dễ nhớ cho mẹ.
   - Tích **Auto Confirm User**, rồi bấm **Create user**.
   - Làm lại y như vậy cho email của bạn.
5. **Authentication** → **Sign In / Providers** (có bản ghi là *Settings*) → **tắt** "Allow new users to sign up" → **Save**.
   Như vậy không ai tự tạo tài khoản được; chỉ người bạn thêm ở bước 4 mới đăng nhập được.
6. **Project Settings** (bánh răng) → **Data API** / **API Keys**, lấy 2 thứ:
   - **Project URL** (dạng `https://abcd.supabase.co`)
   - Khóa **anon public** (hoặc **Publishable key**)

   Dán 2 thứ này vào file `config.js`, hoặc gửi cho Claude để nó điền giúp.
   ⚠️ **Không bao giờ** dùng khóa **service_role** hay **secret**.

## Bước 2. Đưa lên GitHub Pages

1. GitHub → **New repository** → tên `rent-tracker`, chọn **Public** → **Create repository**.
2. Bấm **uploading an existing file** → kéo **tất cả file trong thư mục này** vào (kể cả thư mục `.github`) → **Commit changes**.
   Repo để công khai cũng không sao: trong đó chỉ có code, không có số liệu. Số liệu nằm trong Supabase và đã khóa theo email.
3. Repo → **Settings** → **Pages** → Source: **Deploy from a branch** → Branch: **main**, thư mục **/ (root)** → **Save**.
4. Đợi 1–2 phút. Link app sẽ có dạng: `https://<tên-github-của-bạn>.github.io/rent-tracker/`

## Bước 3. Cài lên điện thoại của mẹ (Android)

1. Mở link app bằng **Chrome**.
2. Bấm **⋮** (góc trên bên phải) → **Cài đặt ứng dụng** (hoặc **Thêm vào màn hình chính**).
3. Mở biểu tượng **Tiền trọ** ở màn hình chính → đăng nhập bằng email và mật khẩu của mẹ (chỉ cần một lần).
4. Lần đầu dùng: bấm **Kiểm tra cài đặt** để sửa giá điện, nước, rác, tiền phòng từng phòng (hoặc nhập *Tiền phòng chung* → **Áp cho cả 9 phòng**) và tên người thuê → **Lưu cài đặt**.

## Dùng hằng tháng

- Mỗi phòng chỉ nhập **số điện tháng này** và **số nước tháng này**; số tháng trước app tự lấy.
  Riêng tháng đầu tiên phải nhập thêm số tháng trước, một lần duy nhất.
- **Hóa đơn** → **Gửi ảnh** → chọn **Zalo** → chọn người thuê.
- Khi người thuê trả tiền, bấm **Chưa thu** để chuyển thành **Đã thu ✓**.
- Mục **Phòng còn nợ** cho biết phòng nào nợ mấy tháng, tổng bao nhiêu.

## Lưu ý

- **Cập nhật tiền rác (chỉ làm 1 lần, nếu database tạo trước khi có tiền rác)**: SQL Editor → chạy
  `alter table public.readings add column if not exists trash bigint;`

- **Sao lưu**: Supabase gói miễn phí không tự sao lưu. Mỗi tháng vào **Cài đặt** → **Tải bản sao lưu**, rồi gửi file vào Zalo "My Documents" hoặc Google Drive.
  Khi cần, bấm **Khôi phục từ bản sao lưu**. Cách này cũng dùng được với file sao lưu tải từ bản app cũ trên Claude.
- **Supabase tự tạm dừng nếu 7 ngày không ai dùng.** File `.github/workflows/keep-supabase-alive.yml` tự gọi database mỗi 3 ngày để tránh việc này.
  Bạn không cần làm gì; chỉ cần nhớ upload cả thư mục `.github` lên GitHub.
- **Đổi mật khẩu cho mẹ**: Supabase → Authentication → Users → bấm vào email của mẹ → **Reset password** (gửi email đặt lại), hoặc xóa user rồi tạo lại.
- **Thêm người được dùng**: tạo user như bước 1.4, rồi chạy trong SQL Editor:
  `insert into public.members (email) values ('email-moi@gmail.com');`
- **Bỏ quyền một người**: Authentication → Users → xóa user đó.
- **Đổi email** (ví dụ mẹ đổi sang email mới). Số liệu không gắn với email nên không mất gì:
  1. Authentication → Users → **Add user** → tạo user với **email mới** + mật khẩu, tích **Auto Confirm User**.
  2. SQL Editor → chạy (sửa 2 email):
     `update public.members set email = 'email-moi@gmail.com' where email = 'email-cu@gmail.com';`
     (hoặc vào **Table Editor** → bảng `members` → bấm vào ô email để sửa)
  3. Authentication → Users → **xóa user email cũ**.
  4. Trên điện thoại: app → **Cài đặt** → **Đăng xuất** → đăng nhập bằng email mới.
