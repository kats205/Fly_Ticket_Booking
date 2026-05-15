# Tech Stack - Airline Reservation System

## Tổng quan kiến trúc

Frontend và Backend tách bạch hoàn toàn, giao tiếp qua REST API. Backend theo hướng Database-First với Clean Architecture. Frontend là Single Page Application gọi API qua HTTPS.

```
React SPA  <-->  ASP.NET Core Web API  <-->  SQL Server (có sẵn)
Vercel           Railway / Render              On-premise / Cloud
```

---

## Backend

### Ngôn ngữ và Framework

| Thành phần | Lựa chọn | Phiên bản |
|---|---|---|
| Runtime | .NET | 8 (LTS) |
| Framework | ASP.NET Core Web API | 8.0 |
| ORM | Entity Framework Core (Database-First) | 8.0 |
| Database Driver | Microsoft.EntityFrameworkCore.SqlServer | 8.0 |

Scaffold entity từ database có sẵn bằng lệnh:

```bash
dotnet ef dbcontext scaffold "ConnectionString" \
  Microsoft.EntityFrameworkCore.SqlServer \
  --output-dir Infrastructure/Persistence/Entities \
  --context AppDbContext \
  --no-onconfiguring
```

### Thư viện chính

| Thư viện | Mục đích |
|---|---|
| MediatR | CQRS - tách biệt Command và Query |
| FluentValidation | Validate nghiệp vụ (BR01-BR20) |
| Mapster | Mapping Entity sang DTO |
| Hangfire | Background job: Booking Expiry, Payment Reconciliation |
| JWT Bearer | Authentication stateless |
| MailKit | Gửi email e-ticket, boarding pass, thông báo hoàn tiền |
| QuestPDF | Sinh file PDF boarding pass và e-ticket |
| Serilog | Structured logging |
| Swashbuckle | Swagger / OpenAPI document |

### Clean Architecture - 4 tầng

```
AirlineBooking.Domain
AirlineBooking.Application
AirlineBooking.Infrastructure
AirlineBooking.API
```

#### Domain

```
Domain/
├── Entities/          -- map từ scaffold EF Core
├── Enums/
│   ├── BookingStatus  -- Pending, Confirmed, Cancelled, Expired, Completed
│   ├── TicketStatus   -- Issued, CheckedIn, Boarded, Cancelled, Rescheduled
│   └── PaymentStatus  -- Pending, Processing, Completed, Failed, Refunded
└── Interfaces/        -- IBookingRepository, IFlightRepository, IPaymentRepository
```

#### Application

```
Application/
├── Features/
│   ├── Flights/
│   │   ├── SearchFlights/       -- UC01
│   │   ├── GetFlightPricing/
│   │   └── GetPriceCalendar/    -- bảng giá 7 ngày
│   ├── Bookings/
│   │   ├── CreateBooking/       -- UC02
│   │   ├── GetBookingDetail/
│   │   └── CancelBooking/       -- UC06
│   ├── Payments/
│   │   ├── InitiatePayment/     -- UC03
│   │   ├── HandleWebhook/
│   │   └── ReconcilePayment/
│   ├── Tickets/
│   │   ├── IssueTicket/
│   │   ├── CheckIn/             -- UC07
│   │   └── GetBoardingPass/
│   ├── Reschedule/
│   │   ├── GetRescheduleQuote/  -- UC04
│   │   └── ConfirmReschedule/
│   ├── Promotions/
│   │   ├── ValidatePromo/       -- UC05
│   │   └── ApplyPromo/
│   ├── Users/
│   │   ├── Register/
│   │   ├── Login/
│   │   └── UpdateProfile/
│   └── Reports/
│       ├── GetDashboard/
│       ├── GetTopRoutes/
│       └── GetFlightPerformance/
├── DTOs/
├── Interfaces/        -- IEmailService, IPaymentGateway, INotificationService
└── Common/
    ├── ValidationBehavior    -- MediatR pipeline
    └── AuditBehavior         -- tự động ghi AuditLog
```

#### Infrastructure

```
Infrastructure/
├── Persistence/
│   ├── AppDbContext
│   ├── Repositories/
│   └── Interceptors/     -- AuditSaveChangesInterceptor
├── Services/
│   ├── VNPayService
│   ├── EmailService
│   └── NotificationService
└── BackgroundJobs/
    ├── BookingExpiryJob          -- quét Pending > 45 phút, set Expired
    └── PaymentReconciliationJob  -- poll gateway cho payment chưa có webhook
```

#### API

```
API/
├── Controllers/
│   ├── AuthController
│   ├── FlightController
│   ├── BookingController
│   ├── PaymentController
│   ├── TicketController
│   ├── RescheduleController
│   ├── PromotionController
│   └── Admin/
│       ├── AdminBookingController
│       ├── AdminFlightController
│       ├── AdminReportController
│       └── AdminPromotionController
├── Middleware/
│   ├── GlobalExceptionHandler
│   └── WebhookSignatureVerifier  -- verify HMAC VNPay
└── Extensions/
    └── ServiceCollectionExtensions
```

### API Endpoints chính

```
POST   /api/auth/register
POST   /api/auth/login
POST   /api/auth/forgot-password

GET    /api/flights/search
GET    /api/flights/{id}/pricing
GET    /api/flights/price-calendar

POST   /api/bookings
GET    /api/bookings/{reference}
POST   /api/bookings/{reference}/cancel

POST   /api/payments/initiate
POST   /api/payments/webhook/vnpay

POST   /api/promotions/validate
POST   /api/promotions/apply

GET    /api/tickets/{id}/boarding-pass
POST   /api/tickets/{id}/checkin

POST   /api/reschedule/quote
POST   /api/reschedule/confirm

GET    /api/admin/reports/dashboard
GET    /api/admin/reports/top-routes
GET    /api/admin/bookings
PATCH  /api/admin/bookings/{id}/confirm
```

### Lưu ý nghiệp vụ quan trọng

**Booking State Machine** - không để controller tự set status tùy tiện:

```
Pending --> Confirmed  (sau khi thanh toán thành công)
Pending --> Expired    (sau 45 phút, do Hangfire job)
Pending --> Cancelled  (admin cancel)
Confirmed --> Cancelled
```

**Concurrency khi tạo booking** (UC02-E1): dùng row-level lock hoặc optimistic concurrency trên `FlightPricing.BookedSeats` để tránh overbooking khi nhiều user đặt cùng lúc.

**AuditLog**: ghi qua `SaveChangesInterceptor` thay vì gọi thủ công từng nơi, bắt buộc cho tất cả thao tác Admin theo BR20.

**Webhook Security**: verify HMAC signature trước khi xử lý kết quả thanh toán (BR08). Tuyệt đối không xử lý callback chưa qua bước verify.

**Hangfire Jobs bắt buộc**:
- `BookingExpiryJob`: chạy mỗi 1 phút, quét Booking `Pending` quá `TimeLimitMinutes`, set `Expired`, release seat
- `PaymentReconciliationJob`: chạy mỗi 15 phút, poll API gateway cho payment `Pending` quá 10 phút chưa có webhook

---

## Frontend

### Ngôn ngữ và Framework

| Thành phần | Lựa chọn | Phiên bản |
|---|---|---|
| Language | TypeScript | 5.x |
| Framework | React | 18 |
| Build Tool | Vite | 5.x |
| UI Library | Ant Design | 5.x |
| Data Fetching | TanStack Query (React Query) | 5.x |
| State Management | Zustand | 4.x |
| HTTP Client | Axios | 1.x |
| Router | React Router | 6.x |
| Date Utility | Day.js | 1.x |

Lý do chọn Ant Design cho domain đặt vé: có sẵn `DateRangePicker`, `Steps` (checkout flow), `Table` phân trang lớn, `Timeline` (lịch sử thanh toán), `Seat Map` có thể tự build từ Grid component.

### Cấu trúc thư mục

```
src/
├── api/
│   ├── axiosInstance.ts      -- base URL, JWT interceptor, refresh token
│   ├── flightApi.ts
│   ├── bookingApi.ts
│   ├── paymentApi.ts
│   └── adminApi.ts
├── components/
│   ├── FlightCard/
│   ├── PriceCalendar/        -- bảng giá 7 ngày
│   ├── BookingCountdown/     -- đồng hồ 45 phút
│   ├── OrderSummary/         -- phân rã giá Base Fare + Tax + Fee + Add-ons
│   ├── SeatMap/              -- sơ đồ ghế check-in
│   └── BoardingPassCard/
├── pages/
│   ├── public/
│   │   ├── SearchFlight/     -- UC01
│   │   ├── FlightResults/    -- danh sách + filter
│   │   ├── SelectFare/       -- UC02: chọn hạng + FareRule
│   │   ├── PassengerInfo/    -- UC02: thông tin hành khách + add-ons
│   │   ├── Checkout/         -- UC03: promo code + chọn thanh toán
│   │   └── BookingResult/    -- kết quả sau redirect từ gateway
│   ├── user/
│   │   ├── MyBookings/
│   │   ├── BookingDetail/
│   │   ├── CheckIn/          -- UC07: sơ đồ ghế
│   │   └── Reschedule/       -- UC04
│   └── admin/
│       ├── Dashboard/        -- charts doanh thu, KPI
│       ├── Flights/          -- CRUD chuyến bay
│       ├── Bookings/         -- tra cứu, xác nhận thủ công
│       ├── Promotions/
│       └── Reports/          -- top routes, airlines, top customers
├── hooks/
│   ├── useFlightSearch.ts
│   ├── useBookingCountdown.ts
│   └── useAuth.ts
├── store/
│   ├── authStore.ts          -- user, token, role
│   └── bookingDraftStore.ts  -- giữ state qua các bước checkout
├── types/
│   ├── flight.types.ts
│   ├── booking.types.ts
│   ├── payment.types.ts
│   └── user.types.ts
└── utils/
    ├── formatCurrency.ts
    └── formatDate.ts
```

### Pattern quan trọng

**Booking Countdown**: component đếm ngược 45 phút, khi hết giờ tự redirect về trang thông báo và disable nút thanh toán. Không để user thanh toán booking đã Expired.

**Flight Search Cache**: dùng TanStack Query với key `['flights', { from, to, date, seatClass, adults }]` để không gọi lại API khi user bấm back từ trang chọn hạng vé.

**Booking Draft**: dùng Zustand để giữ state qua các bước `SearchFlight -> SelectFare -> PassengerInfo -> Checkout`, tránh mất dữ liệu khi user back/forward.

**Payment Redirect**: sau khi redirect về từ gateway (VNPay), trang `BookingResult` poll trạng thái booking qua TanStack Query `refetchInterval` cho đến khi status không còn `Pending`.

**Role-based Routing**: dùng React Router với `ProtectedRoute` component kiểm tra role từ Zustand store, redirect về login nếu chưa xác thực hoặc không đủ quyền.

---

## Deployment

### Môi trường MVP

| Layer | Service | Ghi chú |
|---|---|---|
| Frontend | Vercel | Free tier, CI/CD tự động từ GitHub |
| Backend | Railway hoặc Render | Free tier, deploy bằng Docker |
| Database | SQL Server hiện có | Giữ nguyên, không thay đổi |
| Background Job | Hangfire | Chạy trong cùng process với Backend |
| Email | Brevo (Sendinblue) | Free 300 emails/ngày |

### Dockerfile cho Backend

```dockerfile
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY . .
RUN dotnet restore
RUN dotnet publish -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "AirlineBooking.API.dll"]
```

### Environment Variables Backend

```
ConnectionStrings__DefaultConnection=Server=...
JwtSettings__Secret=...
JwtSettings__ExpiryMinutes=60
VNPay__TmnCode=...
VNPay__HashSecret=...
Email__SmtpHost=smtp.brevo.com
Email__Username=...
Email__Password=...
Hangfire__DashboardPath=/hangfire
BookingSettings__TimeLimitMinutes=45
```

---

## Tóm tắt lựa chọn cuối

| Hạng mục | Công nghệ |
|---|---|
| Backend Language | C# / .NET 8 |
| Backend Framework | ASP.NET Core Web API |
| Architecture | Clean Architecture + CQRS (MediatR) |
| Database Access | EF Core 8, Database-First scaffold |
| Authentication | JWT Bearer |
| Background Jobs | Hangfire |
| PDF Generation | QuestPDF |
| Email | MailKit + Brevo SMTP |
| Frontend Language | TypeScript |
| Frontend Framework | React 18 + Vite |
| UI Library | Ant Design 5 |
| State Management | Zustand |
| Data Fetching | TanStack Query |
| HTTP Client | Axios |
| Router | React Router 6 |
| Deploy Frontend | Vercel |
| Deploy Backend | Railway / Render (Docker) |
