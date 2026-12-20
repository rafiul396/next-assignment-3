# EventHive Event Booking System

## Project Overview

EventHive is a PostgreSQL database project for an event booking platform.
It stores users, events and bookings, and answers practical questions such as which events have never received a booking, which tech events still have seats, and how much each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.
- One user can book the same event more than once, and one event can be booked by many users.
- Roles and booking statuses use `CHECK` constraints instead of `ENUM` types, so the allowed values are easy to change later.
- A booking keeps its total price as it was on the day of booking. A later change to an event's ticket price does not change old bookings.
- The number of available seats of an event always stays between zero and the total capacity.
- A new event starts with all seats available (`available_seats` equals `total_seats`).
- A cancelled booking stays in the booking history, its seats are restored, and it is excluded from ticket sales and revenue.
- An organizer can only book tickets for events run by someone else.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically, and `updated_at` is refreshed whenever a row changes.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

## Database Tables

### Users Table

Stores the people who use the platform.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `name` (required)
- `email` (Unique, required)
- `password` (required, hashed)
- `role` (`attendee` or `organizer`, default `attendee`)
- `created_at`, `updated_at`

### Events Table

Stores the events that organizers run.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `title` (required, not unique because different events can share a title)
- `description` (required)
- `category` (required)
- `date` (required, date and time with time zone)
- `location` (required)
- `total_seats` (greater than 0)
- `available_seats` (between 0 and `total_seats`)
- `price` (0 or more, two decimal places)
- `organizer_id` (Foreign Key referencing Users)
- `created_at`, `updated_at`

### Bookings Table

Stores every time a user books tickets for an event. It links users and events.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `event_id` (Foreign Key referencing Events)
- `attendee_id` (Foreign Key referencing Users)
- `tickets_booked` (at least 1)
- `total_price` (0 or more, fixed at booking time)
- `status` (`confirmed` or `cancelled`, default `confirmed`)
- `created_at`, `updated_at`

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|---|---|---|
| User → Events (organizes) | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attendance) | M:N | M:N | A user can attend many events and an event can have many attendees. The bookings table sits in the middle and holds the extra data such as ticket count, total price and status. |

## ERD

[EventHive ERD](https://drawsql.app/teams/md-rafiul-islam/diagrams/eventhive)

## queries.sql Explanation

All four queries are written in the `queries.sql` file, in order, and each one is labelled with a comment.

### Query 1: INNER JOIN

**Requirement:**
Show every booking with the attendee's name and the event's title, lowest booking ID first.

**Explanation:**
The `bookings` table is joined to `users` through `attendee_id` and to `events` through `event_id`, both with `INNER JOIN`.
Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost.
Confirmed and cancelled bookings both appear, and `ORDER BY` booking ID gives the required order.

### Query 2: NOT EXISTS

**Requirement:**
Find events that have never received a booking.

**Explanation:**
For each event, the inner `SELECT` looks for any row in `bookings` that points to it.
`NOT EXISTS` keeps the event only when that search finds nothing.
An event whose only bookings were cancelled still has booking history, so it is not listed.

### Query 3: WHERE

**Requirement:**
List tech events that have at least one available seat and start on or after 1 February 2027, 09:00 in Dhaka.

**Explanation:**
Three conditions are joined with `AND`: the category is tech, `available_seats` is above zero, and the event date is on or after the fixed cutoff `2027-02-01 09:00:00+06` (the cutoff itself is included).
Because the cutoff is a fixed timestamp with a time zone, the result stays the same no matter when or where the query is run.
The result is sorted by start time, then by event ID.

### Query 4: GROUP BY and HAVING

**Requirement:**
Find events with more than two confirmed bookings and show the number of confirmed bookings, total tickets sold and revenue for each.

**Explanation:**
`WHERE` removes cancelled bookings before the grouping happens, because `WHERE` filters rows.
`GROUP BY` event ID makes one group per event, which keeps two events with the same title separate.
`HAVING` then removes groups with two or fewer confirmed bookings, because `HAVING` filters groups after `COUNT` and `SUM` are calculated.
The result is sorted by revenue (highest first), then by event ID.

## Key Features

- Clean three-table design with proper keys and constraints
- Price snapshot stored at booking time
- Seats released on cancellation, while the booking stays in history
- Use of `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT` and `SUM`
- Queries tested in PostgreSQL against the provided sample dataset

## Viva Video

Video link: https://drive.google.com/file/d/1RKHnZzWSSl5fRsAlkxYXDdWGcoqvPgRu/view?usp=sharing

## Conclusion

EventHive shows how an event booking platform can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.