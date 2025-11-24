# 🎓 Virtual Classroom Attendance Verifier

A decentralized smart contract for managing virtual classroom attendance on the Stacks blockchain. This system enables instructors to create classrooms, manage student enrollments, and verify attendance through cryptographic proof.

## 📋 Features

- 🏫 **Classroom Management**: Create and manage virtual classrooms
- 👥 **Student Enrollment**: Enroll students in classrooms  
- ⏰ **Attendance Sessions**: Create time-limited attendance sessions
- ✅ **Attendance Verification**: Students mark attendance with verification codes
- 📊 **Analytics**: Track attendance rates and generate reports
- 🔒 **Secure Verification**: Cryptographic verification of attendance records

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/stacks/clarinet) installed
- [Node.js](https://nodejs.org/) for testing
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/Virtual-Classroom-Attendance-Verifier.git
cd Virtual-Classroom-Attendance-Verifier
```

2. Install dependencies:
```bash
npm install
```

3. Check contract:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## 📖 Contract Functions

### Public Functions

#### 🏫 `create-classroom`
Creates a new virtual classroom.
```clarity
(create-classroom (name (string-ascii 50)) (description (string-ascii 200)))
```
**Parameters:**
- `name`: Classroom name (max 50 characters)
- `description`: Classroom description (max 200 characters)

**Returns:** `(ok classroom-id)` on success

#### 👤 `enroll-student`
Enrolls a student in a classroom (instructor only).
```clarity
(enroll-student (classroom-id uint) (student principal))
```
**Parameters:**
- `classroom-id`: Target classroom ID
- `student`: Student's principal address

**Returns:** `(ok true)` on success

#### 📅 `create-attendance-session`
Creates a new attendance session (instructor only).
```clarity
(create-attendance-session (classroom-id uint) (session-name (string-ascii 50)) (duration-blocks uint))
```
**Parameters:**
- `classroom-id`: Classroom ID
- `session-name`: Session name (max 50 characters)
- `duration-blocks`: Session duration in blocks

**Returns:** `(ok session-id)` on success

#### ✋ `mark-attendance`
Marks student attendance for an active session.
```clarity
(mark-attendance (session-id uint) (verification-code (string-ascii 20)))
```
**Parameters:**
- `session-id`: Active session ID
- `verification-code`: Unique verification code (max 20 characters)

**Returns:** `(ok true)` on success

#### 🔒 `close-attendance-session`
Closes an attendance session (instructor only).
```clarity
(close-attendance-session (session-id uint))
```

#### 🎛️ `update-classroom-status`
Updates classroom active status (instructor only).
```clarity
(update-classroom-status (classroom-id uint) (is-active bool))
```

### Read-Only Functions

#### 📋 `get-classroom`
Retrieves classroom information.
```clarity
(get-classroom (classroom-id uint))
```

#### 🎓 `get-student-enrollment`
Gets student enrollment details.
```clarity
(get-student-enrollment (classroom-id uint) (student principal))
```

#### 📊 `get-attendance-session`
Retrieves attendance session details.
```clarity
(get-attendance-session (session-id uint))
```

#### ✅ `get-attendance-record`
Gets specific attendance record.
```clarity
(get-attendance-record (session-id uint) (student principal))
```

#### 🔍 `verify-attendance`
Verifies attendance with verification code.
```clarity
(verify-attendance (session-id uint) (student principal) (verification-code (string-ascii 20)))
```

#### 📈 `get-student-attendance-rate`
Calculates student's attendance rate as percentage.
```clarity
(get-student-attendance-rate (classroom-id uint) (student principal))
```

#### ⏰ `is-session-active`
Checks if an attendance session is currently active.
```clarity
(is-session-active (session-id uint))
```

#### 🔢 `get-current-block`
Returns current block height.
```clarity
(get-current-block)
```

#### ✔️ `is-enrollment-valid`
Checks if a student is enrolled in a classroom.
```clarity
(is-enrollment-valid (classroom-id uint) (student principal))
```

## 💡 Usage Examples

### Creating a Classroom
```clarity
;; Instructor creates a new classroom
(contract-call? .Virtual-Classroom-Attendance-Verifier create-classroom "Blockchain 101" "Introduction to blockchain technology")
```

### Enrolling Students
```clarity
;; Instructor enrolls a student
(contract-call? .Virtual-Classroom-Attendance-Verifier enroll-student u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Creating Attendance Session
```clarity
;; Create 1-hour session (approximately 60 blocks)
(contract-call? .Virtual-Classroom-Attendance-Verifier create-attendance-session u1 "Week 1 Lecture" u60)
```

### Marking Attendance
```clarity
;; Student marks attendance with verification code
(contract-call? .Virtual-Classroom-Attendance-Verifier mark-attendance u1 "ABC123XYZ")
```

### Checking Attendance Rate
```clarity
;; Get student's attendance percentage
(contract-call? .Virtual-Classroom-Attendance-Verifier get-student-attendance-rate u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## 🔧 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | `err-owner-only` | Action restricted to contract owner |
| 101 | `err-not-found` | Resource not found |
| 102 | `err-already-exists` | Resource already exists |
| 103 | `err-unauthorized` | Unauthorized access |
| 104 | `err-invalid-input` | Invalid input parameters |
| 105 | `err-session-not-active` | Session is not active |
| 106 | `err-already-marked` | Attendance already marked |
| 107 | `err-session-ended` | Session has ended |
| 108 | `err-not-enrolled` | Student not enrolled |

## 🧪 Testing

Run the test suite:
```bash
npm test
```

The tests cover:
- ✅ Classroom creation and management
- ✅ Student enrollment flows
- ✅ Attendance session lifecycle
- ✅ Attendance marking and verification
- ✅ Error handling and edge cases
- ✅ Access control and authorization

## 🚀 Deployment

1. Configure your deployment settings in `settings/Devnet.toml`
2. Deploy to devnet:
```bash
clarinet deployments apply -p settings/Devnet.toml
```

For mainnet deployment, update the configuration accordingly.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋 Support

For questions or issues:
- Open an issue on GitHub
- Check the [Stacks documentation](https://docs.stacks.co/)
- Join the [Stacks Discord](https://discord.gg/stacks)

---

Built with ❤️ for the Stacks ecosystem
