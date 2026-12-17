# Quality Requirements

## Interoperability (design time)

- We need to be able to integrate different kinds of smart laundry machines within days of gettingtheir specification, i.e. without having to change a big part of the system.
- the system already has a Laundry IoT adapter which can be overwritten, so we don't need a change to the architexture

`O==Need to integrate a new Laundry adapter==[Laundry IoT adapter]==Overwrite the component to use the new machines' interface==>~Days of work`

## Availability (run time)

- We need the invoice generation job to run reliably once a month
- The Invoice Generation job must have an ability to send an email to a technician to fix it if some error occurs during the job, it currently doesn't have that.

`O==A failure during the Invoice Generation Job==[Invoice Generator Job]==Email the technician to fix it manually==>Invoices still arrive within the month`

## Proposed additional quality requirements

### Performance (run time)

- During peak use, when 100 students are concurrently searching for study-room or gym slots and the monthly invoice job is running, the system must return search results within 2 seconds for at least 95% of requests, measured from the UI submitting the search to displaying the results.
- Components involved include the Facility Booking View, API Application, Background Worker and shared Database.

### Data integrity (run time)

- When 20 students simultaneously request the same available study-room slot, exactly one request must create and confirm a booking. The other 19 must receive a message that the slot has just been taken. The system must store exactly one booking for that slot.
- Components involved include the Booking & Facility Service, Facility & Task Repository and Database.

### Confidentiality (run time)

- When a signed-in Student, Housekeeper or Technician requests a student's registration documents through the API, the system must deny every request and return zero document contents or download links. Administrators must be able to retrieve those documents for registration review.
- Components involved include Auth & RBAC Middleware and Resident Management.

### Usability (run time)

- In a task-based usability test, at least 9 of 10 first-time student users must be able to submit a valid room maintenance request and find its confirmation within 2 minutes, without assistance.
- The scenario covers the maintenance request form, its validation feedback and the submission confirmation in the UI.

### Auditability (run time)

- Every successful room maintenance status change must record the task ID, staff account, previous status, new status and timestamp. Given a task ID, an administrator must be able to reconstruct the complete sequence of status changes within 2 minutes.
- Components involved include Facility Booking, the Audit Logger and the Database.

### Testability (design time)

- Developers must be able to verify payment webhook handling in an automated CI run using simulated provider events. The tests must cover crediting a balance once for a valid event, leaving it unchanged for an invalid signature, and leaving it unchanged when an already processed event is redelivered. The full webhook test suite must finish within 2 minutes on the standard CI runner without live provider credentials.
- The scenario covers the Billing & Payments webhook integration and its test environment.
