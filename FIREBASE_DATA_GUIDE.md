# Firebase Data Seeding Guide

To see real data in your app, you need to populate your Firestore database. Here is the structure and a helper script to get you started.

## 1. Firestore Structure

Create the following collections and fields in your Firebase Console:

### `states` Collection
| Field | Type | Description |
| :--- | :--- | :--- |
| `name` | string | e.g., "Haryana" |
| `imageUrl` | string | URL for the state card image |

### `cities` Collection
| Field | Type | Description |
| :--- | :--- | :--- |
| `name` | string | e.g., "Gurugram" |
| `stateId` | string | The Document ID of the state this city belongs to |

### `routes` Collection
| Field | Type | Description |
| :--- | :--- | :--- |
| `busName` | string | e.g., "Haryana Roadways" |
| `busType` | string | e.g., "Express" |
| `departureTime` | string | e.g., "08:30 AM" |
| `arrivalTime` | string | e.g., "11:45 AM" |
| `duration` | string | e.g., "3h 15m" |
| `price` | string | e.g., "₹240" |
| `tags` | array | e.g., `["Fastest", "AC"]` |
| `sourceCityId` | string | The Document ID of the source city |
| `destinationCityId` | string | The Document ID of the destination city |

---

## 2. Automated Seeding Script

I've created a script in `lib/scripts/seed_data.dart` that you can run to populate common data.

### How to run:
1. Ensure your Firebase project is configured (`flutterfire configure`).
2. Open your terminal and navigate to the project root:
   ```bash
   cd bus_timetable
   ```
3. Run the following command:
   ```bash
   flutter run lib/scripts/seed_data.dart -d chrome
   ```

> [!IMPORTANT]
> This script is for initial setup. Running it multiple times may create duplicate entries unless you add check-logic.
