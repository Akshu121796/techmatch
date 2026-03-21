require('dotenv').config()
const express  = require('express')
const cors     = require('cors')
const mongoose = require('mongoose')
const bcrypt   = require('bcryptjs')
const jwt      = require('jsonwebtoken')

const app = express()
app.use(cors())
app.use(express.json())

// ── Connect to MongoDB ──
mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log('MongoDB connected successfully'))
  .catch(err => { console.error('MongoDB connection failed:', err); process.exit(1) })

const JWT_SECRET = process.env.JWT_SECRET

// ── User Schema (covers all 3 roles) ──
const userSchema = new mongoose.Schema({
  // Shared fields
  firstName:   { type: String, required: true },
  lastName:    { type: String, required: true },
  email:       { type: String, required: true, unique: true, lowercase: true },
  password:    { type: String, required: true },
  phone:       String,
  bio:         String,
  skills:      [String],
  github:      String,
  linkedin:    String,
  role:        { type: String, enum: ['admin', 'mentor', 'participant'], required: true },

  // Mentor-only fields
  designation:       String,
  company:           String,
  experienceYears:   Number,
  availabilityHours: Number,
  portfolio:         String,
  menteeLevel:       { type: String, enum: ['beginner', 'intermediate', 'advanced'] },
  meetingMode:       { type: String, enum: ['online', 'offline', 'hybrid'] },
  mentorshipType:    [String],

  // Participant-only fields
  branch:      String,
  year:        String,
  achievement: String,
  leetcode:    String,
}, { timestamps: true })

const User = mongoose.model('User', userSchema)

// ── Auth middleware ──
function authMiddleware(req, res, next) {
  const token = req.headers.authorization?.split(' ')[1]
  if (!token) return res.status(401).json({ message: 'No token provided' })
  try {
    req.user = jwt.verify(token, JWT_SECRET)
    next()
  } catch {
    res.status(401).json({ message: 'Invalid or expired token' })
  }
}

// ── ROUTE: Sign up (Admin / Mentor / Participant) ──
app.post('/signup', async (req, res) => {
  try {
    const { email, password, role } = req.body

    // Check if email already exists
    const existing = await User.findOne({ email: email.toLowerCase() })
    if (existing) {
      return res.status(400).json({ message: 'An account with this email already exists' })
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10)

    // Create user with all provided fields
    const user = await User.create({ ...req.body, email: email.toLowerCase(), password: hashedPassword })

    // Return token immediately so user is logged in after signup
    const token = jwt.sign(
      { id: user._id, role: user.role },
      JWT_SECRET,
      { expiresIn: '7d' }
    )

    res.status(200).json({
      message: 'Account created successfully',
      token,
      user: {
        id:        user._id,
        firstName: user.firstName,
        lastName:  user.lastName,
        email:     user.email,
        role:      user.role,
      }
    })
  } catch (err) {
    console.log(err)
    res.status(500).json({ message: err.message })
  }
})

// ── ROUTE: Sign in (all 3 roles use this same endpoint) ──
app.post('/login', async (req, res) => {
  try {
    const { email, password, role } = req.body

    // Find user by email
    const user = await User.findOne({ email: email.toLowerCase() })
    if (!user) {
      return res.status(400).json({ message: 'No account found with this email' })
    }

    // Check password
    const passwordMatch = await bcrypt.compare(password, user.password)
    if (!passwordMatch) {
      return res.status(400).json({ message: 'Incorrect password' })
    }

    // Check role matches — prevents a participant logging in as admin etc.
    if (role && user.role !== role) {
      return res.status(403).json({
        message: `This account is registered as ${user.role}, not ${role}`
      })
    }

    const token = jwt.sign(
      { id: user._id, role: user.role },
      JWT_SECRET,
      { expiresIn: '7d' }
    )

    res.status(200).json({
      message: 'Login successful',
      token,
      user: {
        id:        user._id,
        firstName: user.firstName,
        lastName:  user.lastName,
        email:     user.email,
        role:      user.role,
      }
    })
  } catch (err) {
    res.status(500).json({ message: err.message })
  }
})

// ── ROUTE: Get current user profile (protected) ──
app.get('/me', authMiddleware, async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password')
    if (!user) return res.status(404).json({ message: 'User not found' })
    res.json(user)
  } catch (err) {
    res.status(500).json({ message: err.message })
  }
})

// ── ROUTE: Update profile (protected) ──
app.put('/me', authMiddleware, async (req, res) => {
  try {
    const { password, role, ...updates } = req.body // prevent changing password/role via this route
    const user = await User.findByIdAndUpdate(req.user.id, updates, { new: true }).select('-password')
    res.json(user)
  } catch (err) {
    res.status(500).json({ message: err.message })
  }
})

const PORT = process.env.PORT || 5000
app.listen(PORT, () => console.log(`Server running on port ${PORT}`))