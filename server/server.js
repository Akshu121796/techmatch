require('dotenv').config()
const express  = require('express')
const cors     = require('cors')
const mongoose = require('mongoose')
const bcrypt   = require('bcryptjs')
const jwt      = require('jsonwebtoken')
<<<<<<< HEAD
const multer   = require('multer')
const path     = require('path')
const fs       = require('fs')
=======
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d

const app = express()
app.use(cors())
app.use(express.json())

<<<<<<< HEAD
const uploadsDir = path.join(__dirname, 'uploads')
if (!fs.existsSync(uploadsDir)) fs.mkdirSync(uploadsDir)
app.use('/uploads', express.static(uploadsDir))

const storage = multer.diskStorage({
  destination: (_, __, cb) => cb(null, uploadsDir),
  filename: (_, file, cb) => cb(null, `${Date.now()}-${file.originalname.replace(/\s+/g, '_')}`),
})
const upload = multer({ storage, limits: { fileSize: 10 * 1024 * 1024 } })

=======
// ── Connect to MongoDB ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log('MongoDB connected successfully'))
  .catch(err => { console.error('MongoDB connection failed:', err); process.exit(1) })

const JWT_SECRET = process.env.JWT_SECRET

<<<<<<< HEAD
// ── Schemas ──
const userSchema = new mongoose.Schema({
  firstName:         { type: String, required: true },
  lastName:          { type: String, required: true },
  email:             { type: String, required: true, unique: true, lowercase: true },
  password:          { type: String, required: true },
  phone:             String,
  bio:               String,
  skills:            [String],
  github:            String,
  linkedin:          String,
  role:              { type: String, enum: ['admin', 'mentor', 'participant'], required: true },
=======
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
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
  designation:       String,
  company:           String,
  experienceYears:   Number,
  availabilityHours: Number,
  portfolio:         String,
  menteeLevel:       { type: String, enum: ['beginner', 'intermediate', 'advanced'] },
  meetingMode:       { type: String, enum: ['online', 'offline', 'hybrid'] },
  mentorshipType:    [String],
<<<<<<< HEAD
  branch:            String,
  year:              String,
  achievement:       String,
  leetcode:          String,
}, { timestamps: true })

const messageSchema = new mongoose.Schema({
  teamId:    { type: mongoose.Schema.Types.ObjectId, ref: 'Team', required: true },
  senderId:  { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  senderName:String,
  text:      { type: String, required: true },
  createdAt: { type: Date, default: Date.now },
})

const teamSchema = new mongoose.Schema({
  name:        { type: String, required: true },
  description: String,
  domain:      String,
  maxSize:     { type: Number, required: true, min: 2, max: 20 },
  leaderId:    { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  members: [{
    userId:    { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    firstName: String,
    lastName:  String,
    email:     String,
    role:      String,
    joinedAt:  { type: Date, default: Date.now },
  }],
  pendingInvites: [{
    userId:    { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    firstName: String,
    lastName:  String,
    email:     String,
    sentAt:    { type: Date, default: Date.now },
  }],
  mentorRequest: {
    mentorId:           { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    mentorName:         String,
    status:             { type: String, enum: ['pending', 'accepted', 'declined'], default: 'pending' },
    sentAt:             Date,
    projectTitle:       String,
    projectDescription: String,
    message:            String,
    projectDocUrl:      String,
    projectDocName:     String,
  },
  mentor: {
    userId:    { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    firstName: String,
    lastName:  String,
  },
  requestedMentorIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
}, { timestamps: true })

const matchSchema = new mongoose.Schema({
  users: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
}, { timestamps: true })

const chatRequestSchema = new mongoose.Schema({
  senderId:   { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  receiverId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  status:     { type: String, enum: ['pending', 'accepted', 'declined'], default: 'pending' },
}, { timestamps: true })

const dmSchema = new mongoose.Schema({
  participants:  [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
  initiatorId:   { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  status:        { type: String, enum: ['pending', 'accepted'], default: 'pending' },
  messages: [{
    senderId:   { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    senderName: String,
    text:       { type: String, required: true },
    createdAt:  { type: Date, default: Date.now },
  }],
}, { timestamps: true })

const sessionSchema = new mongoose.Schema({
  mentorId:  { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  studentId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' }, // null for team sessions
  teamId:    { type: mongoose.Schema.Types.ObjectId, ref: 'Team' }, // null for individual sessions
  date:      { type: Date, required: true },
  duration:  { type: Number, required: true },
  topics:    [String],
  notes:     String,
}, { timestamps: true })

const individualMentorRequestSchema = new mongoose.Schema({
  studentId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  mentorId:  { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  status:    { type: String, enum: ['pending', 'accepted', 'declined'], default: 'pending' },
  expiresAt: { type: Date, default: () => new Date(Date.now() + 2 * 24 * 60 * 60 * 1000) },
  purpose:   { type: String, default: '' },
  aboutMe:   { type: String, default: '' },
  skills:    [{ type: String }],
  helpWith:  { type: String, default: '' },
}, { timestamps: true })

const goalSchema = new mongoose.Schema({
  teamId:      { type: mongoose.Schema.Types.ObjectId, ref: 'Team', required: true },
  title:       { type: String, required: true },
  deadline:    { type: Date },
  createdBy:   { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  completed:   { type: Boolean, default: false },
  completedAt: { type: Date },
  milestones: [{
    text:        { type: String, required: true },
    completed:   { type: Boolean, default: false },
    completedAt: { type: Date },
  }],
  attachments: [{
    name:       { type: String, required: true },
    filename:   { type: String, required: true },
    mimetype:   { type: String },
    uploadedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    uploadedAt: { type: Date, default: Date.now },
  }],
}, { timestamps: true })

const notificationSchema = new mongoose.Schema({
  recipientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  type:        { type: String, required: true },
  title:       { type: String, required: true },
  body:        { type: String, required: true },
  meta:        { type: mongoose.Schema.Types.Mixed, default: {} },
  read:        { type: Boolean, default: false },
}, { timestamps: true })

const User    = mongoose.model('User',    userSchema)
const Team    = mongoose.model('Team',    teamSchema)
const Message = mongoose.model('Message', messageSchema)
const Match       = mongoose.model('Match',       matchSchema)
const ChatRequest = mongoose.model('ChatRequest', chatRequestSchema)
const DM          = mongoose.model('DM',          dmSchema)
const IndividualMentorRequest = mongoose.model('IndividualMentorRequest', individualMentorRequestSchema)
const Session      = mongoose.model('Session',      sessionSchema)
const Goal         = mongoose.model('Goal',         goalSchema)
const Notification = mongoose.model('Notification', notificationSchema)

// ── Middleware ──
=======

  // Participant-only fields
  branch:      String,
  year:        String,
  achievement: String,
  leetcode:    String,
}, { timestamps: true })

const User = mongoose.model('User', userSchema)

// ── Auth middleware ──
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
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

<<<<<<< HEAD
async function createNotif(recipientId, type, title, body, meta = {}) {
  try {
    await Notification.create({ recipientId, type, title, body, meta })
    console.log(`[Notif] created  type=${type}  recipient=${recipientId}`)
  } catch (e) {
    console.error(`[Notif] FAILED  type=${type}  recipient=${recipientId}  err=${e.message}`)
  }
}

function adminOnly(req, res, next) {
  authMiddleware(req, res, () => {
    if (req.user.role !== 'admin') return res.status(403).json({ message: 'Admin access only' })
    next()
  })
}

// ════════════════════════════════
// AUTH ROUTES
// ════════════════════════════════

app.post('/signup', async (req, res) => {
  try {
    const { email, password } = req.body
    const existing = await User.findOne({ email: email.toLowerCase() })
    if (existing) return res.status(400).json({ message: 'An account with this email already exists' })
    const hashed = await bcrypt.hash(password, 10)
    const user = await User.create({ ...req.body, email: email.toLowerCase(), password: hashed })
    const token = jwt.sign({ id: user._id, role: user.role }, JWT_SECRET, { expiresIn: '7d' })
    res.status(200).json({ message: 'Account created successfully', token,
      user: { id: user._id, firstName: user.firstName, lastName: user.lastName, email: user.email, role: user.role }
    })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/login', async (req, res) => {
  try {
    const { email, password, role } = req.body
    const user = await User.findOne({ email: email.toLowerCase() })
    if (!user) return res.status(400).json({ message: 'No account found with this email' })
    const match = await bcrypt.compare(password, user.password)
    if (!match) return res.status(400).json({ message: 'Incorrect password' })
    if (role && user.role !== role) return res.status(403).json({ message: `This account is registered as ${user.role}, not ${role}` })
    const token = jwt.sign({ id: user._id, role: user.role }, JWT_SECRET, { expiresIn: '7d' })
    res.status(200).json({ message: 'Login successful', token,
      user: { id: user._id, firstName: user.firstName, lastName: user.lastName, email: user.email, role: user.role }
    })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

=======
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
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
app.get('/me', authMiddleware, async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password')
    if (!user) return res.status(404).json({ message: 'User not found' })
    res.json(user)
<<<<<<< HEAD
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.put('/me', authMiddleware, async (req, res) => {
  try {
    const { password, role, ...updates } = req.body
    const user = await User.findByIdAndUpdate(req.user.id, updates, { new: true }).select('-password')
    res.json(user)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Search users by email (for inviting to team)
app.get('/users/search', authMiddleware, async (req, res) => {
  try {
    const { email } = req.query
    if (!email) return res.status(400).json({ message: 'Email query required' })
    const users = await User.find({
      email: { $regex: email.toLowerCase(), $options: 'i' },
      role: 'participant',
      _id: { $ne: req.user.id }
    }).select('-password').limit(10)
    res.json(users)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get all participants except the current user (for swipe/find-team screen)
app.get('/users/participants', authMiddleware, async (req, res) => {
  try {
    const users = await User.find({ role: 'participant', _id: { $ne: req.user.id } }).select('-password')
    res.json(users)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get all mentors (for sending mentor request)
app.get('/mentors', authMiddleware, async (req, res) => {
  try {
    const mentors = await User.find({ role: 'mentor' }).select('-password')
    res.json(mentors)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ════════════════════════════════
// TEAM ROUTES
// ════════════════════════════════

// Create team
app.post('/teams', authMiddleware, async (req, res) => {
  try {
    const teamCount = await Team.countDocuments({ 'members.userId': req.user.id })
    if (teamCount >= 5) return res.status(400).json({ message: 'You can be in a maximum of 5 teams' })
    const { name, description, domain, maxSize } = req.body
    const leader = await User.findById(req.user.id)
    const team = await Team.create({
      name, description, domain, maxSize,
      leaderId: req.user.id,
      members: [{
        userId: req.user.id,
        firstName: leader.firstName,
        lastName: leader.lastName,
        email: leader.email,
        role: 'leader',
      }],
    })
    res.status(200).json(team)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get all teams I belong to (member or mentor) with last message summary
app.get('/teams/chats-summary', authMiddleware, async (req, res) => {
  try {
    const teams = await Team.find({
      $or: [
        { 'members.userId': req.user.id },
        { 'mentor.userId':  req.user.id },
      ]
    })
    const summaries = await Promise.all(teams.map(async (t) => {
      const lastMsg = await Message.findOne({ teamId: t._id }).sort({ createdAt: -1 })
      return {
        _id:           t._id,
        name:          t.name,
        domain:        t.domain ?? '',
        memberCount:   t.members.length,
        lastMessage:   lastMsg?.text        ?? '',
        lastMessageAt: lastMsg?.createdAt   ?? null,
        lastSenderName:lastMsg?.senderName  ?? '',
      }
    }))
    res.json(summaries)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get teams where I am the assigned mentor
app.get('/teams/mentored', authMiddleware, async (req, res) => {
  try {
    const teams = await Team.find({ 'mentor.userId': req.user.id })
    res.json(teams)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Browse all teams (excluding teams the user is already in)
app.get('/teams/all', authMiddleware, async (req, res) => {
  try {
    const teams = await Team.find({ 'members.userId': { $ne: req.user.id } })
      .sort({ createdAt: -1 })
    res.json(teams)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get my teams (teams I'm in)
app.get('/teams/mine', authMiddleware, async (req, res) => {
  try {
    const teams = await Team.find({ 'members.userId': req.user.id })
    res.json(teams)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get team by ID
app.get('/teams/:id', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    res.json(team)
  } catch (err) { res.status(500).json({ message: err.message }) }
})


app.post('/teams/:id/invite', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    if (team.leaderId.toString() !== req.user.id) return res.status(403).json({ message: 'Only the leader can invite members' })
    if (team.members.length >= team.maxSize) return res.status(400).json({ message: `Team is full (max ${team.maxSize})` })
    const { userId } = req.body
    const invitee = await User.findById(userId)
    if (!invitee) return res.status(404).json({ message: 'User not found' })
    if (team.members.some(m => m.userId.toString() === userId)) return res.status(400).json({ message: 'User is already a member' })
    if (team.pendingInvites.some(i => i.userId.toString() === userId)) return res.status(400).json({ message: 'Invite already sent' })
    team.pendingInvites.push({ userId, firstName: invitee.firstName, lastName: invitee.lastName, email: invitee.email })
    await team.save()
    await createNotif(userId, 'team_invite',
      `Team invite: ${team.name}`,
      `You've been invited to join the team "${team.name}".`,
      { teamId: team._id })
    res.json({ message: 'Invite sent', team })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/teams/:id/accept', authMiddleware, async (req, res) => {
  try {
    const teamCount = await Team.countDocuments({ 'members.userId': req.user.id })
    if (teamCount >= 5) return res.status(400).json({ message: 'You can be in a maximum of 5 teams' })
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    const idx = team.pendingInvites.findIndex(i => i.userId.toString() === req.user.id)
    if (idx === -1) return res.status(400).json({ message: 'No invite found' })
    const invitee = await User.findById(req.user.id)
    team.pendingInvites.splice(idx, 1)
    team.members.push({ userId: req.user.id, firstName: invitee.firstName, lastName: invitee.lastName, email: invitee.email, role: 'member' })
    await team.save()
    await createNotif(team.leaderId, 'invite_accepted',
      `${invitee.firstName} joined ${team.name}`,
      `${invitee.firstName} ${invitee.lastName} accepted your invite and joined the team.`,
      { teamId: team._id })
    res.json({ message: 'Joined team', team })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/teams/:id/decline', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    team.pendingInvites = team.pendingInvites.filter(i => i.userId.toString() !== req.user.id)
    await team.save()
    res.json({ message: 'Invite declined' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/invites', authMiddleware, async (req, res) => {
  try {
    const teams = await Team.find({ 'pendingInvites.userId': req.user.id })
    res.json(teams)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Delete team (leader only)
app.delete('/teams/:id', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    if (team.leaderId.toString() !== req.user.id) return res.status(403).json({ message: 'Only the leader can delete the team' })
    await Message.deleteMany({ teamId: req.params.id })
    await Team.findByIdAndDelete(req.params.id)
    res.json({ message: 'Team deleted' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.delete('/teams/:id/members/:userId', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    if (team.leaderId.toString() !== req.user.id) return res.status(403).json({ message: 'Only the leader can remove members' })
    team.members = team.members.filter(m => m.userId.toString() !== req.params.userId)
    await team.save()
    res.json({ message: 'Member removed', team })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/teams/:id/mentor-request', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    if (team.leaderId.toString() !== req.user.id) return res.status(403).json({ message: 'Only the leader can send mentor requests' })
    // Enforce 2-day cooldown on pending requests
    if (team.mentorRequest && team.mentorRequest.status === 'pending') {
      const TWO_DAYS_MS = 2 * 24 * 60 * 60 * 1000
      const elapsed = Date.now() - new Date(team.mentorRequest.sentAt).getTime()
      if (elapsed < TWO_DAYS_MS) {
        const hoursLeft = Math.ceil((TWO_DAYS_MS - elapsed) / (1000 * 60 * 60))
        const label = hoursLeft >= 24 ? `${Math.ceil(hoursLeft / 24)} day(s)` : `${hoursLeft} hour(s)`
        return res.status(400).json({ message: `A request is already pending. You can send a new one in ${label} if the mentor hasn't responded.` })
      }
    }
    const { mentorId, projectTitle, projectDescription, message, projectDocUrl, projectDocName } = req.body
    const mentor = await User.findById(mentorId)
    if (!mentor || mentor.role !== 'mentor') return res.status(404).json({ message: 'Mentor not found' })
    // Block duplicate requests to the same mentor
    const alreadyRequested = (team.requestedMentorIds || []).some(id => id.toString() === mentorId)
    if (alreadyRequested) return res.status(409).json({ message: 'A request has already been sent to this mentor' })
    team.mentorRequest = {
      mentorId, mentorName: `${mentor.firstName} ${mentor.lastName}`,
      status: 'pending', sentAt: new Date(),
      projectTitle, projectDescription, message, projectDocUrl, projectDocName,
    }
    team.requestedMentorIds = [...(team.requestedMentorIds || []), mentorId]
    await team.save()
    await createNotif(mentorId, 'mentor_request',
      `Mentorship request from ${team.name}`,
      `Team "${team.name}" has sent you a mentorship request for their project.`,
      { teamId: team._id })
    res.json({ message: 'Mentor request sent', team })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/teams/:id/mentor-respond', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    if (!team.mentorRequest || team.mentorRequest.mentorId.toString() !== req.user.id) return res.status(403).json({ message: 'No request found' })
    const { action } = req.body
    team.mentorRequest.status = action === 'accept' ? 'accepted' : 'declined'
    let mentorName = ''
    if (action === 'accept') {
      const mentor = await User.findById(req.user.id)
      team.mentor = { userId: req.user.id, firstName: mentor.firstName, lastName: mentor.lastName }
      mentorName = `${mentor.firstName} ${mentor.lastName}`
    } else {
      const mentor = await User.findById(req.user.id)
      mentorName = `${mentor.firstName} ${mentor.lastName}`
    }
    await team.save()
    if (action === 'accept') {
      await createNotif(team.leaderId, 'mentor_accepted',
        `Mentor accepted your request`,
        `${mentorName} accepted the mentorship request for team "${team.name}".`,
        { teamId: team._id })
    } else {
      await createNotif(team.leaderId, 'mentor_declined',
        `Mentor declined your request`,
        `${mentorName} declined the mentorship request for team "${team.name}".`,
        { teamId: team._id })
    }
    res.json({ message: `Request ${action}ed`, team })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/mentor-requests', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'mentor') return res.status(403).json({ message: 'Mentors only' })
    const [pending, accepted] = await Promise.all([
      Team.find({ 'mentorRequest.mentorId': req.user.id, 'mentorRequest.status': 'pending' }),
      Team.find({ 'mentor.userId': req.user.id }),
    ])
    res.json({ pending, accepted })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ── Individual mentor requests (student → mentor) ──

app.post('/mentor-requests', authMiddleware, async (req, res) => {
  try {
    const { mentorId, purpose, aboutMe, skills, helpWith } = req.body
    console.log('[POST /mentor-requests] studentId:', req.user.id, 'mentorId:', mentorId)
    if (!mentorId) return res.status(400).json({ message: 'mentorId required' })
    const mentor = await User.findById(mentorId)
    if (!mentor || mentor.role !== 'mentor') return res.status(404).json({ message: 'Mentor not found' })
    const existing = await IndividualMentorRequest.findOne({ studentId: req.user.id, mentorId })
    if (existing) return res.status(409).json({ message: 'You already sent a request to this mentor' })
    const request = await IndividualMentorRequest.create({
      studentId: req.user.id, mentorId,
      purpose: purpose || '', aboutMe: aboutMe || '',
      skills: Array.isArray(skills) ? skills : [], helpWith: helpWith || '',
    })
    console.log('[POST /mentor-requests] created:', request._id, 'mentorId stored:', request.mentorId)
    res.status(201).json({ request })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/mentor-requests/mine', authMiddleware, async (req, res) => {
  try {
    const requests = await IndividualMentorRequest.find({ studentId: req.user.id })
      .populate('mentorId', 'firstName lastName')
    res.json(requests.map(r => ({
      _id: r._id,
      mentorId: r.mentorId?._id,
      mentorName: r.mentorId ? `${r.mentorId.firstName} ${r.mentorId.lastName}` : '',
      status: r.status,
      expiresAt: r.expiresAt,
    })))
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/mentor-requests/incoming', authMiddleware, async (req, res) => {
  try {
    console.log('[GET /mentor-requests/incoming] querying mentorId:', req.user.id, 'role:', req.user.role)
    const requests = await IndividualMentorRequest.find({ mentorId: req.user.id, status: 'pending' })
      .populate('studentId', 'firstName lastName skills bio branch year')
    console.log('[GET /mentor-requests/incoming] found:', requests.length, 'requests')
    res.json(requests.map(r => ({
      _id: r._id,
      studentId: r.studentId,
      expiresAt: r.expiresAt,
      status: r.status,
      purpose:  r.purpose  || '',
      aboutMe:  r.aboutMe  || '',
      skills:   r.skills   || [],
      helpWith: r.helpWith || '',
    })))
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/mentor-requests/mentees', authMiddleware, async (req, res) => {
  try {
    const requests = await IndividualMentorRequest.find({ mentorId: req.user.id, status: 'accepted' })
      .populate('studentId', 'firstName lastName skills bio branch year')
      .sort({ updatedAt: -1 })
    // deduplicate — keep only the most recent accepted request per student
    const seen = new Set()
    const unique = requests.filter(r => {
      const sid = r.studentId?._id?.toString()
      if (!sid || seen.has(sid)) return false
      seen.add(sid)
      return true
    })
    res.json(unique.map(r => ({
      _id: r._id,
      studentId: r.studentId,
      acceptedAt: r.updatedAt,
    })))
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.patch('/mentor-requests/:id/respond', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'mentor') return res.status(403).json({ message: 'Mentors only' })
    const request = await IndividualMentorRequest.findById(req.params.id)
    if (!request) return res.status(404).json({ message: 'Request not found' })
    if (request.mentorId.toString() !== req.user.id) return res.status(403).json({ message: 'Not your request' })
    const { action } = req.body
    request.status = action === 'accepted' ? 'accepted' : 'declined'
    await request.save()
    res.json({ message: `Request ${request.status}` })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.delete('/mentor-requests/:id', authMiddleware, async (req, res) => {
  try {
    const request = await IndividualMentorRequest.findById(req.params.id)
    if (!request) return res.status(404).json({ message: 'Request not found' })
    if (request.studentId.toString() !== req.user.id) return res.status(403).json({ message: 'Not your request' })
    await request.deleteOne()
    res.json({ message: 'Request cancelled' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/teams/:id/messages', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    const isMember = team.members.some(m => m.userId.toString() === req.user.id)
    const isMentor = team.mentor?.userId?.toString() === req.user.id
    if (!isMember && !isMentor) return res.status(403).json({ message: 'Not a team member' })
    const messages = await Message.find({ teamId: req.params.id }).sort({ createdAt: 1 }).limit(100)
    res.json(messages)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/teams/:id/messages', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    const isMember = team.members.some(m => m.userId.toString() === req.user.id)
    const isMentor = team.mentor?.userId?.toString() === req.user.id
    if (!isMember && !isMentor) return res.status(403).json({ message: 'Not a team member' })
    const sender = await User.findById(req.user.id)
    const message = await Message.create({
      teamId: req.params.id, senderId: req.user.id,
      senderName: `${sender.firstName} ${sender.lastName}`, text: req.body.text,
    })
    res.status(200).json(message)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/admin/users', adminOnly, async (req, res) => {
  try {
    const users = await User.find({}).select('-password').sort({ createdAt: -1 })
    res.json(users)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/admin/stats', adminOnly, async (req, res) => {
  try {
    const [total, mentors, participants, admins, teams] = await Promise.all([
      User.countDocuments(),
      User.countDocuments({ role: 'mentor' }),
      User.countDocuments({ role: 'participant' }),
      User.countDocuments({ role: 'admin' }),
      Team.countDocuments(),
    ])
    res.json({ total, mentors, participants, admins, teams })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.delete('/admin/users/:id', adminOnly, async (req, res) => {
  try {
    await User.findByIdAndDelete(req.params.id)
    res.json({ message: 'User deleted successfully' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ════════════════════════════════
// CHAT REQUEST ROUTES
// ════════════════════════════════

// Send a chat request (idempotent — won't duplicate)
app.post('/chat-requests', authMiddleware, async (req, res) => {
  try {
    const { userId } = req.body
    if (!userId) return res.status(400).json({ message: 'userId required' })
    const me = req.user.id
    if (me === userId) return res.status(400).json({ message: 'Cannot request yourself' })
    // Already matched?
    const alreadyMatched = await Match.findOne({ users: { $all: [me, userId] } })
    if (alreadyMatched) return res.status(400).json({ message: 'Already connected' })
    // Already has a pending request in either direction?
    const existing = await ChatRequest.findOne({
      $or: [
        { senderId: me, receiverId: userId },
        { senderId: userId, receiverId: me },
      ],
      status: 'pending',
    })
    if (existing) return res.json(existing)
    const request = await ChatRequest.create({ senderId: me, receiverId: userId })
    res.json(request)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get incoming pending chat requests for the current user
app.get('/chat-requests/incoming', authMiddleware, async (req, res) => {
  try {
    const requests = await ChatRequest.find({ receiverId: req.user.id, status: 'pending' })
      .populate('senderId', '-password')
    const result = requests.map(r => ({
      requestId:  r._id,
      userId:     r.senderId._id,
      firstName:  r.senderId.firstName,
      lastName:   r.senderId.lastName,
      skills:     r.senderId.skills,
      bio:        r.senderId.bio,
      github:     r.senderId.github,
      linkedin:   r.senderId.linkedin,
      year:       r.senderId.year,
      sentAt:     r.createdAt,
    }))
    res.json(result)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Accept a chat request → creates a Match
app.post('/chat-requests/:id/accept', authMiddleware, async (req, res) => {
  try {
    const request = await ChatRequest.findById(req.params.id)
    if (!request) return res.status(404).json({ message: 'Request not found' })
    if (request.receiverId.toString() !== req.user.id)
      return res.status(403).json({ message: 'Not your request' })
    request.status = 'accepted'
    await request.save()
    // Create match (idempotent)
    const existing = await Match.findOne({ users: { $all: [request.senderId, request.receiverId] } })
    if (!existing) await Match.create({ users: [request.senderId, request.receiverId] })
    res.json({ message: 'Request accepted' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Decline a chat request
app.post('/chat-requests/:id/decline', authMiddleware, async (req, res) => {
  try {
    const request = await ChatRequest.findById(req.params.id)
    if (!request) return res.status(404).json({ message: 'Request not found' })
    if (request.receiverId.toString() !== req.user.id)
      return res.status(403).json({ message: 'Not your request' })
    request.status = 'declined'
    await request.save()
    res.json({ message: 'Request declined' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ════════════════════════════════
// MATCH ROUTES
// ════════════════════════════════

// Record a match between current user and another user (idempotent)
app.post('/matches', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    const { userId } = req.body
    if (!userId) return res.status(400).json({ message: 'userId required' })
    const existing = await Match.findOne({ users: { $all: [me, userId] } })
    if (existing) return res.json(existing)
    const match = await Match.create({ users: [me, userId] })
    res.json(match)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get all matches for the current user, populated with the other user's profile
app.get('/matches', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    const matches = await Match.find({ users: me }).populate('users', '-password')
    const result = matches.map(m => {
      const other = m.users.find(u => u._id.toString() !== me)
      if (!other) return null
      return {
        matchId:   m._id,
        userId:    other._id,
        firstName: other.firstName,
        lastName:  other.lastName,
        skills:    other.skills,
        bio:       other.bio,
        github:    other.github,
        linkedin:  other.linkedin,
        year:      other.year,
        matchedAt: m.createdAt,
      }
    }).filter(Boolean)
    res.json(result)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ════════════════════════════════
// DIRECT MESSAGE ROUTES
// ════════════════════════════════

// Helper: get the other participant's User doc
async function _otherUser(convo, myId) {
  const otherId = convo.participants.find(p => p.toString() !== myId)
  return otherId ? User.findById(otherId).select('-password') : null
}

// Every person the user has matched with, merged with their DM state
app.get('/dm/conversations', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    const matches = await Match.find({ users: me }).populate('users', '-password')
    const result = await Promise.all(matches.map(async m => {
      const other = m.users.find(u => u._id.toString() !== me)
      if (!other) return null
      const dm   = await DM.findOne({ participants: { $all: [me, other._id] } })
      const last = dm?.messages[dm.messages.length - 1]
      return {
        userId:      other._id,
        firstName:   other.firstName,
        lastName:    other.lastName,
        skills:      other.skills  ?? [],
        bio:         other.bio     ?? '',
        year:        other.year    ?? '',
        lastMessage: last?.text    ?? '',
        sentAt:      last?.createdAt ?? m.createdAt,
        dmStatus:    dm?.status    ?? 'none',
        isInitiator: dm ? dm.initiatorId?.toString() === me.toString() : true,
      }
    }))
    const sorted = result
      .filter(Boolean)
      .sort((a, b) => new Date(b.sentAt) - new Date(a.sentAt))
    res.json(sorted)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Incoming message requests (pending DMs where I am NOT the initiator)
app.get('/dm/requests', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    const convos = await DM.find({ participants: me, initiatorId: { $ne: me }, status: 'pending' })
    const result = await Promise.all(convos.map(async c => {
      const other = await _otherUser(c, me)
      if (!other) return null
      const last = c.messages[c.messages.length - 1]
      return { convoId: c._id, userId: other._id, firstName: other.firstName, lastName: other.lastName,
               skills: other.skills, bio: other.bio, year: other.year,
               lastMessage: last?.text ?? '', sentAt: last?.createdAt ?? c.createdAt }
    }))
    res.json(result.filter(Boolean))
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Accepted DMs (conversations the current user is part of, status=accepted)
app.get('/dm/accepted', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    const convos = await DM.find({ participants: me, status: 'accepted' })
    const result = await Promise.all(convos.map(async c => {
      const other = await _otherUser(c, me)
      if (!other) return null
      const last = c.messages[c.messages.length - 1]
      return { convoId: c._id, userId: other._id, firstName: other.firstName, lastName: other.lastName,
               skills: other.skills, bio: other.bio, year: other.year,
               lastMessage: last?.text ?? '', sentAt: last?.createdAt ?? c.createdAt }
    }))
    res.json(result.filter(Boolean))
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Accept a message request
app.post('/dm/:userId/accept', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    const convo = await DM.findOne({ participants: { $all: [me, req.params.userId] } })
    if (!convo) return res.status(404).json({ message: 'Conversation not found' })
    if (convo.initiatorId?.toString() === me) return res.status(400).json({ message: 'You started this chat' })
    convo.status = 'accepted'
    await convo.save()
    // Also create a match so both users appear in each other's match list
    const existing = await Match.findOne({ users: { $all: [me, req.params.userId] } })
    if (!existing) await Match.create({ users: [me, req.params.userId] })
    res.json({ message: 'Accepted' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Decline a message request (deletes the conversation)
app.post('/dm/:userId/decline', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    await DM.deleteOne({ participants: { $all: [me, req.params.userId] } })
    res.json({ message: 'Declined' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get or create DM — returns { messages, status, initiatorId }
app.get('/dm/:userId', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    const other = req.params.userId
    let convo = await DM.findOne({ participants: { $all: [me, other] } })
    if (!convo) convo = await DM.create({ participants: [me, other], initiatorId: me, status: 'pending', messages: [] })
    res.json({ messages: convo.messages, status: convo.status, initiatorId: convo.initiatorId })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Send a DM (only initiator can send while pending; both can send once accepted)
app.post('/dm/:userId', authMiddleware, async (req, res) => {
  try {
    const me = req.user.id
    const other = req.params.userId
    let convo = await DM.findOne({ participants: { $all: [me, other] } })
    if (!convo) convo = await DM.create({ participants: [me, other], initiatorId: me, status: 'pending', messages: [] })
    const isInitiator = convo.initiatorId?.toString() === me
    if (!isInitiator && convo.status === 'pending')
      return res.status(403).json({ message: 'Accept the request to reply' })
    const sender = await User.findById(me)
    convo.messages.push({ senderId: me, senderName: `${sender.firstName} ${sender.lastName}`, text: req.body.text, createdAt: new Date() })
    await convo.save()
    res.json(convo.messages[convo.messages.length - 1])
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ── Sessions ──

// Mentor: list of accepted students available to log a session with
app.get('/sessions/my-students', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'mentor') return res.status(403).json({ message: 'Mentors only' })
    const accepted = await IndividualMentorRequest.find({ mentorId: req.user.id, status: 'accepted' })
      .populate('studentId', 'firstName lastName')
    // Deduplicate by student _id in case of multiple accepted requests for the same student
    const seen = new Set()
    const unique = accepted.filter(r => {
      const id = r.studentId._id.toString()
      if (seen.has(id)) return false
      seen.add(id)
      return true
    })
    res.json(unique.map(r => ({ _id: r.studentId._id, name: `${r.studentId.firstName} ${r.studentId.lastName}` })))
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Mentor: log a session
app.post('/sessions', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'mentor') return res.status(403).json({ message: 'Mentors only' })
    const { studentId, date, duration, topics, notes } = req.body
    if (!studentId || !date || !duration) return res.status(400).json({ message: 'studentId, date, and duration are required' })
    const session = await Session.create({ mentorId: req.user.id, studentId, date: new Date(date), duration, topics: topics || [], notes: notes || '' })
    await session.populate('studentId', 'firstName lastName')
    res.status(201).json(session)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Mentor: get all their sessions + impact stats
app.get('/sessions/mentor', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'mentor') return res.status(403).json({ message: 'Mentors only' })
    const sessions = await Session.find({ mentorId: req.user.id })
      .populate('studentId', 'firstName lastName')
      .sort({ date: -1 })
    const totalMinutes = sessions.reduce((s, x) => s + x.duration, 0)
    const uniqueStudents = new Set(sessions.map(s => s.studentId._id.toString())).size
    res.json({ sessions, stats: { totalSessions: sessions.length, totalMinutes, uniqueStudents } })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Student: get their session history
app.get('/sessions/student', authMiddleware, async (req, res) => {
  try {
    const sessions = await Session.find({ studentId: req.user.id })
      .populate('mentorId', 'firstName lastName designation company')
      .sort({ date: -1 })
    res.json(sessions)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Mentor: delete a session
app.delete('/sessions/:id', authMiddleware, async (req, res) => {
  try {
    const session = await Session.findById(req.params.id)
    if (!session) return res.status(404).json({ message: 'Session not found' })
    if (session.mentorId.toString() !== req.user.id) return res.status(403).json({ message: 'Not your session' })
    await session.deleteOne()
    res.json({ message: 'Deleted' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ── Team sessions ──

// Log a session for a team (team's mentor only)
app.post('/sessions/team', authMiddleware, async (req, res) => {
  try {
    const { teamId, date, duration, topics, notes } = req.body
    if (!teamId || !date || !duration) return res.status(400).json({ message: 'teamId, date, and duration are required' })
    const team = await Team.findById(teamId)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    if (!team.mentor || team.mentor.userId.toString() !== req.user.id)
      return res.status(403).json({ message: 'Only this team\'s mentor can log sessions' })
    const session = await Session.create({
      mentorId: req.user.id, teamId, date: new Date(date),
      duration, topics: topics || [], notes: notes || '',
    })
    res.status(201).json(session)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// Get all sessions for a team (any team member or the mentor)
app.get('/sessions/team/:teamId', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.teamId)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    const isMember = team.members.some(m => m.userId.toString() === req.user.id)
    const isMentor = team.mentor?.userId?.toString() === req.user.id
    if (!isMember && !isMentor) return res.status(403).json({ message: 'Not a team member' })
    const sessions = await Session.find({ teamId: req.params.teamId })
      .populate('mentorId', 'firstName lastName designation company')
      .sort({ date: -1 })
    res.json(sessions)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ── Mentor goal stats (all mentored teams in one request) ──

app.get('/mentor/goal-stats', authMiddleware, async (req, res) => {
  try {
    const teams = await Team.find({ 'mentor.userId': req.user.id }, '_id name')
    const teamIds = teams.map(t => t._id)
    const goals = await Goal.find({ teamId: { $in: teamIds } }, 'teamId completed milestones')
    const stats = teams.map(t => {
      const tGoals = goals.filter(g => g.teamId.toString() === t._id.toString())
      const total     = tGoals.length
      const completed = tGoals.filter(g => g.completed).length
      // milestone sub-progress across all goals
      const totalMs     = tGoals.reduce((s, g) => s + g.milestones.length, 0)
      const completedMs = tGoals.reduce((s, g) => s + g.milestones.filter(m => m.completed).length, 0)
      return { teamId: t._id, teamName: t.name, total, completed, totalMilestones: totalMs, completedMilestones: completedMs }
    })
    res.json(stats)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

// ── Goal Board ──

async function _canAccessGoals(teamId, userId) {
  const team = await Team.findById(teamId)
  if (!team) return false
  const isMember = team.members.some(m => m.userId?.toString() === userId)
  const isMentor = team.mentor?.userId?.toString() === userId
  return isMember || isMentor
}

async function _canDeleteGoal(teamId, userId) {
  const team = await Team.findById(teamId)
  if (!team) return false
  const leaderId = team.leaderId?.toString?.() ?? team.leaderId?.toString()
  const isMentor = team.mentor?.userId?.toString() === userId
  return leaderId === userId || isMentor
}

app.get('/teams/:id/goals', authMiddleware, async (req, res) => {
  try {
    if (!await _canAccessGoals(req.params.id, req.user.id))
      return res.status(403).json({ message: 'Not a team member' })
    const goals = await Goal.find({ teamId: req.params.id }).sort({ createdAt: -1 })
    res.json(goals)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/teams/:id/goals', authMiddleware, async (req, res) => {
  try {
    const team = await Team.findById(req.params.id)
    if (!team) return res.status(404).json({ message: 'Team not found' })
    if (team.mentor?.userId?.toString() !== req.user.id)
      return res.status(403).json({ message: 'Only the mentor can add goals' })
    const { title, deadline, milestones } = req.body
    if (!title?.trim()) return res.status(400).json({ message: 'Title required' })
    const goal = await Goal.create({
      teamId:     req.params.id,
      title:      title.trim(),
      deadline:   deadline ? new Date(deadline) : undefined,
      createdBy:  req.user.id,
      milestones: (milestones ?? []).map(t => ({ text: t, completed: false })),
    })
    const memberIds = team.members.map(m => m.userId.toString())
    await Promise.all(memberIds.map(uid =>
      createNotif(uid, 'new_goal',
        `New goal: ${goal.title}`,
        `Your mentor added a new goal to team "${team.name}".`,
        { teamId: team._id, goalId: goal._id })
    ))
    res.status(201).json(goal)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.delete('/teams/:id/goals/:goalId', authMiddleware, async (req, res) => {
  try {
    if (!await _canDeleteGoal(req.params.id, req.user.id))
      return res.status(403).json({ message: 'Only the leader or mentor can delete goals' })
    await Goal.findByIdAndDelete(req.params.goalId)
    res.json({ message: 'Deleted' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.patch('/teams/:id/goals/:goalId/toggle', authMiddleware, async (req, res) => {
  try {
    if (!await _canAccessGoals(req.params.id, req.user.id))
      return res.status(403).json({ message: 'Not a team member' })
    const goal = await Goal.findById(req.params.goalId)
    if (!goal) return res.status(404).json({ message: 'Goal not found' })
    goal.completed   = !goal.completed
    goal.completedAt = goal.completed ? new Date() : undefined
    await goal.save()
    res.json(goal)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/teams/:id/goals/:goalId/milestones', authMiddleware, async (req, res) => {
  try {
    if (!await _canAccessGoals(req.params.id, req.user.id))
      return res.status(403).json({ message: 'Not a team member' })
    const goal = await Goal.findById(req.params.goalId)
    if (!goal) return res.status(404).json({ message: 'Goal not found' })
    const { text } = req.body
    if (!text?.trim()) return res.status(400).json({ message: 'Text required' })
    goal.milestones.push({ text: text.trim(), completed: false })
    await goal.save()
    res.json(goal)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.patch('/teams/:id/goals/:goalId/milestones/:milestoneId/toggle', authMiddleware, async (req, res) => {
  try {
    if (!await _canAccessGoals(req.params.id, req.user.id))
      return res.status(403).json({ message: 'Not a team member' })
    const goal = await Goal.findById(req.params.goalId)
    if (!goal) return res.status(404).json({ message: 'Goal not found' })
    const ms = goal.milestones.id(req.params.milestoneId)
    if (!ms) return res.status(404).json({ message: 'Milestone not found' })
    ms.completed   = !ms.completed
    ms.completedAt = ms.completed ? new Date() : undefined
    await goal.save()
    res.json(goal)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.delete('/teams/:id/goals/:goalId/milestones/:milestoneId', authMiddleware, async (req, res) => {
  try {
    if (!await _canAccessGoals(req.params.id, req.user.id))
      return res.status(403).json({ message: 'Not a team member' })
    const goal = await Goal.findById(req.params.goalId)
    if (!goal) return res.status(404).json({ message: 'Goal not found' })
    goal.milestones.pull(req.params.milestoneId)
    await goal.save()
    res.json(goal)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/teams/:id/goals/:goalId/attachments', authMiddleware, upload.single('file'), async (req, res) => {
  try {
    if (!await _canAccessGoals(req.params.id, req.user.id))
      return res.status(403).json({ message: 'Not a team member' })
    if (!req.file) return res.status(400).json({ message: 'No file uploaded' })
    const goal = await Goal.findById(req.params.goalId)
    if (!goal) return res.status(404).json({ message: 'Goal not found' })
    goal.attachments.push({
      name:       req.file.originalname,
      filename:   req.file.filename,
      mimetype:   req.file.mimetype,
      uploadedBy: req.user.id,
    })
    await goal.save()
    res.json(goal)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.delete('/teams/:id/goals/:goalId/attachments/:attachmentId', authMiddleware, async (req, res) => {
  try {
    if (!await _canAccessGoals(req.params.id, req.user.id))
      return res.status(403).json({ message: 'Not a team member' })
    const goal = await Goal.findById(req.params.goalId)
    if (!goal) return res.status(404).json({ message: 'Goal not found' })
    const att = goal.attachments.id(req.params.attachmentId)
    if (!att) return res.status(404).json({ message: 'Attachment not found' })
    const filePath = path.join(uploadsDir, att.filename)
    goal.attachments.pull(req.params.attachmentId)
    await goal.save()
    fs.unlink(filePath, () => {})
    res.json(goal)
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.get('/health', (req, res) => res.json({ status: 'ok' }))

// ════════════════════════════════
// NOTIFICATION ROUTES
// ════════════════════════════════

app.get('/notifications', authMiddleware, async (req, res) => {
  try {
    const notifs = await Notification.find({ recipientId: req.user.id })
      .sort({ createdAt: -1 }).limit(50)
    console.log(`[Notif] GET  user=${req.user.id}  found=${notifs.length}`)
    res.json(notifs)
  } catch (err) {
    console.error('[Notif] GET error:', err.message)
=======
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
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
    res.status(500).json({ message: err.message })
  }
})

<<<<<<< HEAD
app.get('/notifications/unread-count', authMiddleware, async (req, res) => {
  try {
    const count = await Notification.countDocuments({ recipientId: req.user.id, read: false })
    res.json({ count })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.patch('/notifications/read-all', authMiddleware, async (req, res) => {
  try {
    await Notification.updateMany({ recipientId: req.user.id, read: false }, { read: true })
    res.json({ message: 'All notifications marked as read' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

app.post('/notifications/test', authMiddleware, async (req, res) => {
  try {
    const notif = await Notification.create({
      recipientId: req.user.id,
      type: 'new_goal',
      title: 'Test notification',
      body: 'If you can see this, the notification pipeline is working.',
      meta: {},
    })
    console.log('[Notif] test created for', req.user.id)
    res.status(201).json(notif)
  } catch (err) {
    console.error('[Notif] test error:', err.message)
    res.status(500).json({ message: err.message })
  }
})

app.patch('/notifications/:id/read', authMiddleware, async (req, res) => {
  try {
    await Notification.findOneAndUpdate(
      { _id: req.params.id, recipientId: req.user.id },
      { read: true }
    )
    res.json({ message: 'Marked as read' })
  } catch (err) { res.status(500).json({ message: err.message }) }
})

=======
>>>>>>> 9929626036f1b7bb4deb6350ffe7c27d3754568d
const PORT = process.env.PORT || 5000
app.listen(PORT, () => console.log(`Server running on port ${PORT}`))