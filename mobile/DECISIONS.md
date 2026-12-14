# Mobile decisions

1. **`/api/me` allows an admin as well as an employee.** The employee area is still the employee home. An admin who opens `/employee` is not redirected away. An employee is still redirected away from `/admin`.

2. **A walk-in phone is optional.** When it is omitted, the booking stores an empty phone. Client lookup still needs a real `+216` number.

3. **Staff booking ignores the public 30-minute lead.** A barber can book someone who is already in the salon. A time that has already started is still refused. The public client flow keeps the 30-minute lead.

4. **A day off is a full day** (`type: off`). The form asks for a date and an optional note.

5. **Service names in the admin form are French and Arabic.** The stored English name copies the French name so the existing model stays valid. The UI never shows English.

6. **The dashboard chart is the count of non-cancelled bookings for the last 7 days.** Revenue on the chart data is the completed total for that day. The two headline numbers are today only.

7. **Android application id is `com.superbarber.app`.** The Kotlin package stays `tn.superbarber.super_barber`.

8. **Reschedule keeps the current time** when the admin does not tap a new slot. The API checks that time again, excluding the booking being moved.

9. **The welcome screen stays reachable while someone is signed in.** Splash still opens staff on their own area. "Changer de profil" asks, then logs out and returns to the hub. Android back on the hub asks before leaving the app. Back from a role root returns to the hub. There is no password-change API, so that row stays disabled.
