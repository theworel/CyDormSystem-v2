# Quality Requirements

## Interoperability (design time)

- We need to be able to integrate different kinds of smart laundry machines within days of gettingtheir specification, i.e. without having to change a big part of the system.
- the system already has a Laundry IoT adapter which can be overwritten, so we don't need a change to the architexture

`O==Need to integrate a new Laundry adapter==[Laundry IoT adapter]==Overwrite the component to use the new machines' interface==>~Days of work`

- Architecture impact. Keep the existing API component design. The Laundry IoT Adapter translates between the booking service and the machine interface. Integrate the new machines inside that adapter while keeping the booking service's commands and events stable.
  - [API Application component diagram](../03-c4-model/c4-l3-api-application.drawio.png)

## Availability (run time)

- We need the invoice generation job to run reliably once a month
- The Invoice Generation job must have an ability to send an email to a technician to fix it if some error occurs during the job, it currently doesn't have that.

`O==A failure during the Invoice Generation Job==[Invoice Generator Job]==Email the technician to fix it manually==>Invoices still arrive within the month`

- Architecture impact. Extend the Background Worker component model. The Job Scheduler reports invoice job failures through the existing Email Notification Service and Mail Provider. The alert identifies the failed run and billing period. After fixing the issue, the technician reruns the same billing period through the scheduler. The Invoice Repository enforces one invoice per resident and billing period, and the job resumes pending deliveries from stored delivery state.
  - [Background Worker component diagram](../03-c4-model/c4-l3-background-worker.drawio.png)

## Proposed additional quality requirements

### Performance (run time)

- During peak use, when 100 students are concurrently searching for study-room or gym slots and the monthly invoice job is running, the system must return search results within 2 seconds for at least 95% of requests, measured from the UI submitting the search to displaying the results.
- Components involved include the Facility Booking View, API Application, Background Worker and shared Database.

`O==100 students concurrently search for study-room or gym slots while monthly invoicing runs==[Facility Booking View and API Application]==Display search results==>At least 95% of searches display results within 2 seconds of submission`

- Architecture impact. Use the existing API Application, Background Worker and shared Database for the first load test. Run the invoice job during the 100-student search test and measure the 95th-percentile time at the UI. Revisit the architecture if the shared database prevents the design from meeting the target.
  - [C4 container diagram](../03-c4-model/c4-l2-container.drawio.png)
  - [Study-room and gym booking dynamic diagram](../03-c4-model/dynamic-diagram/study-room-gym-booking-dynamic-diagram.drawio.png)

### Data integrity (run time)

- When 20 students simultaneously request the same available study-room slot, exactly one request must create and confirm a booking. The other 19 must receive a message that the slot has just been taken. The system must store exactly one booking for that slot.
- Components involved include the Booking & Facility Service, Facility & Task Repository and Database.

`O==20 students simultaneously request the same available study-room slot==[Booking & Facility Service and Facility & Task Repository]==Check availability and save the booking atomically==>Exactly 1 booking saved and confirmed, and 19 students told the slot was taken`

- Architecture impact. Keep the existing booking design. The Facility & Task Repository checks availability and creates the booking atomically in the Database. Verify with the 20-request scenario that one booking is saved and the API returns a conflict to the other students.
  - [Study-room and gym booking dynamic diagram](../03-c4-model/dynamic-diagram/study-room-gym-booking-dynamic-diagram.drawio.png)
  - [API Application component diagram](../03-c4-model/c4-l3-api-application.drawio.png)

### Confidentiality (run time)

- When a signed-in Student, Housekeeper or Technician requests a student's registration documents through the API, the system must deny every request and return zero document contents or download links. Administrators must be able to retrieve those documents for registration review.
- Components involved include Auth & RBAC Middleware and Resident Management.

`O==A signed-in Student, Housekeeper or Technician requests registration documents through the API==[Auth & RBAC Middleware]==Deny access and allow Administrators to retrieve documents for review==>All requests from those 3 roles denied, with 0 document contents or download links returned`

- Architecture impact. Use the existing Auth & RBAC Middleware to enforce administrator-only access at the API before the Resident & Doc Repository retrieves registration documents. Verify the rule for all four roles and treat document contents and download links as protected data.
  - [API Application component diagram](../03-c4-model/c4-l3-api-application.drawio.png)
  - [Student registration dynamic diagram](../03-c4-model/dynamic-diagram/student-registration-dynamic-diagram.png)

### Usability (run time)

- In a task-based usability test, at least 9 of 10 first-time student users must be able to submit a valid room maintenance request and find its confirmation within 2 minutes, without assistance.
- The scenario covers the maintenance request form, its validation feedback and the submission confirmation in the UI.

`O==First-time students try to submit a room maintenance request without assistance==[Room maintenance request form]==Show validation feedback and confirm the request after saving it==>At least 9 of 10 submit a valid request and find the confirmation within 2 minutes`

- Architecture impact. Use the existing UI and room request API. The UI presents validation feedback and shows confirmation after the API saves the request. Validate the two-minute target through the first-time user test.
  - [C4 container diagram](../03-c4-model/c4-l2-container.drawio.png)
  - [API Application component diagram](../03-c4-model/c4-l3-api-application.drawio.png)

### Auditability (run time)

- Every successful room maintenance status change must record the task ID, staff account, previous status, new status and timestamp. Given a task ID, an administrator must be able to reconstruct the complete sequence of status changes within 2 minutes.
- Components involved include Facility Booking, the Audit Logger and the Database.

`O==Staff change a maintenance task's status and an Administrator looks up its history by task ID==[Maintenance & Cleaning Service and Audit Logger]==Record each successful change with task ID, staff account, previous and new status, and timestamp==>The Administrator can reconstruct the full history within 2 minutes`

- Architecture impact. Extend the API component responsibilities. The Maintenance & Cleaning Service records each successful transition through the Audit Logger in the same database transaction as the status update. An administrator retrieves the history by task ID through the service. Auth & RBAC Middleware restricts this lookup to administrators.
  - [API Application component diagram](../03-c4-model/c4-l3-api-application.drawio.png)

### Testability (design time)

- Developers must be able to verify payment webhook handling in an automated CI run using simulated provider events. The tests must cover crediting a balance once for a valid event, leaving it unchanged for an invalid signature, and leaving it unchanged when an already processed event is redelivered. The full webhook test suite must finish within 2 minutes on the standard CI runner without live provider credentials.
- The scenario covers the Billing & Payments webhook integration and its test environment.

`O==Developers run payment webhook tests with simulated provider events in CI==[Billing & Payments webhook integration]==Verify that a valid event credits the balance once and that invalid signatures and redeliveries leave it unchanged==>Full suite finishes within 2 minutes without live provider credentials`

- Architecture impact. Extend the development/testing model with a CI runner that sends simulated webhook requests to the existing API handler using a test signing key and isolated test data. After signature verification, the Billing Repository records the unique provider event ID in the same database transaction as the balance credit. The tests verify valid, invalid-signature and redelivered events against the resulting balance.
  - [Development and testing deployment diagram](../03-c4-model/c4-deployment-dev.drawio.png)
  - [API Application component diagram](../03-c4-model/c4-l3-api-application.drawio.png)
