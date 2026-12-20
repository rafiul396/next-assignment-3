-- Query 1: Booking history (INNER JOIN)
-- Show every booking (confirmed and cancelled) with the attendee's name
-- and the event's title, ordered by booking ID from lowest to highest.
SELECT b.id             AS booking_id,
       u.name           AS attendee_name,
       e.id             AS event_id,
       e.title          AS event_title,
       b.tickets_booked,
       b.total_price,
       b.status
FROM bookings b
INNER JOIN users  u ON u.id = b.attendee_id
INNER JOIN events e ON e.id = b.event_id
ORDER BY b.id ASC;

-- Query 2: Events with no booking history (NOT EXISTS)
-- Find events that have never received any booking.
-- An event with only cancelled bookings still has history, so it is not listed.
SELECT e.id       AS event_id,
       e.title,
       e.category
FROM events e
WHERE NOT EXISTS (
  SELECT 1
  FROM bookings b
  WHERE b.event_id = e.id
)
ORDER BY e.id ASC;

-- Query 3: Available tech events (WHERE, AND, ORDER BY)
-- Find tech events that still have a free seat and start on or after
-- 1 February 2027, 09:00 Dhaka time. The cutoff is fixed, so the result
-- does not change depending on the day the query is run.
SELECT e.id AS event_id,
       e.title,
       e.available_seats,
       e.price
FROM events e
WHERE e.category = 'tech'
  AND e.available_seats >= 1
  AND e.date >= '2027-02-01 09:00:00+06'
ORDER BY e.date ASC, e.id ASC;

-- Query 4: Ticket sales and revenue (WHERE, GROUP BY, HAVING, COUNT, SUM)
-- For events with more than two confirmed bookings, show the number of
-- confirmed bookings, total tickets sold and revenue, highest revenue first.
SELECT e.id                 AS event_id,
       e.title,
       COUNT(*)             AS confirmed_bookings,
       SUM(b.tickets_booked) AS tickets_sold,
       SUM(b.total_price)   AS revenue
FROM events e
INNER JOIN bookings b ON b.event_id = e.id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(*) > 2
ORDER BY revenue DESC, e.id ASC;