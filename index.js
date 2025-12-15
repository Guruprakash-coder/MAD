// 1. Import Dependencies
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const axios = require('axios'); // Required for API calls

// --- IMPORTANT: ADD YOUR EDAMAM API KEYS HERE ---
const EDAMAM_APP_ID = "984a05f2"; // <-- PASTE YOUR APP ID
const EDAMAM_APP_KEY = "84cf884aaf5896918354c9fcc5c68e55"; // <-- PASTE YOUR APP KEY

// 2. Initialize Express App and Middleware
const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

// --- Mongoose Schemas ---
const UserSchema = new mongoose.Schema({
  username: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  createdAt: { type: Date, default: Date.now }
});
const User = mongoose.model('User', UserSchema);

const WorkoutSchema = new mongoose.Schema({
  userId: { type: String, required: true },
  title: { type: String, required: true },
  type: { type: String, required: true },
  duration: { type: Number, required: true },
  date: { type: Date, default: Date.now }
});
const Workout = mongoose.model('Workout', WorkoutSchema);

const FoodLogSchema = new mongoose.Schema({
    userId: { type: String, required: true },
    foodName: { type: String, required: true },
    calories: { type: Number, required: true },
    protein: { type: Number, required: true },
    carbs: { type: Number, required: true },
    fats: { type: Number, required: true },
    date: { type: Date, required: true }
});
const FoodLog = mongoose.model('FoodLog', FoodLogSchema);

// 4. Connect to Database and Start Server
const connectionString = 'mongodb+srv://MadFitness:Guru0598@cluster0.j5wuusb.mongodb.net/maddb?retryWrites=true&w=majority&appName=Cluster0';
mongoose.connect(connectionString)
  .then(() => {
    console.log('✅ MongoDB connected successfully!');
    app.listen(PORT, () => {
      console.log(`🚀 Server is running on http://localhost:${PORT}`);
    });
  })
  .catch(err => {
    console.error('Could not connect to MongoDB', err);
  });

// 5. --- API ROUTES ---

// --- Auth Routes ---
app.post('/api/auth/register', async (req, res) => {
    try {
        const { username, password } = req.body;
        const existingUser = await User.findOne({ username });
        if (existingUser) {
            return res.status(400).json({ message: "Username already exists." });
        }
        const newUser = new User({ username, password });
        await newUser.save();
        res.status(201).json({ message: "User created successfully", user: newUser });
    } catch (error) {
        res.status(500).json({ message: "Error registering user", error });
    }
});

app.post('/api/auth/login', async (req, res) => {
    try {
        const { username, password } = req.body;
        const user = await User.findOne({ username, password });
        if (!user) {
            return res.status(401).json({ message: "Invalid credentials" });
        }
        res.status(200).json({ message: "Login successful", user });
    } catch (error) {
        res.status(500).json({ message: "Error logging in", error });
    }
});


// --- Workout Routes ---
app.post('/api/workouts', async (req, res) => {
    try {
        const newWorkout = new Workout({ ...req.body });
        const savedWorkout = await newWorkout.save();
        res.status(201).json(savedWorkout);
    } catch (error) {
        res.status(400).json({ message: 'Error saving workout', error });
    }
});

app.get('/api/workouts/:userId', async (req, res) => {
    try {
        const workouts = await Workout.find({ userId: req.params.userId }).sort({ date: -1 });
        res.json(workouts);
    } catch (error) {
        res.status(500).json({ message: 'Error fetching workouts', error });
    }
});


// --- Nutrition Routes ---

// Food search route that connects to Edamam API
app.get('/api/food/search/:query', async (req, res) => {
    const query = req.params.query;
    const url = `https://api.edamam.com/api/food-database/v2/parser?ingr=${query}&app_id=${EDAMAM_APP_ID}&app_key=${EDAMAM_APP_KEY}`;

    try {
        const response = await axios.get(url);
        const formattedData = response.data.hints.map(item => {
            const nutrients = item.food.nutrients;
            return {
                name: item.food.label,
                calories: nutrients.ENERC_KCAL || 0,
                protein: nutrients.PROCNT || 0,
                carbs: nutrients.CHOCDF || 0,
                fats: nutrients.FAT || 0
            };
        });
        res.json(formattedData);
    } catch (error) {
        res.status(500).json({ message: "Error searching for food", error });
    }
});

app.post('/api/nutrition', async (req, res) => {
    try {
        const newFoodLog = new FoodLog({ ...req.body });
        const savedFoodLog = await newFoodLog.save();
        res.status(201).json(savedFoodLog);
    } catch (error) {
        res.status(400).json({ message: 'Error saving food log', error });
    }
});

app.get('/api/nutrition/:userId/:date', async (req, res) => {
    try {
        const startOfDay = new Date(req.params.date);
        startOfDay.setHours(0, 0, 0, 0);
        
        const endOfDay = new Date(req.params.date);
        endOfDay.setHours(23, 59, 59, 999);

        const foodLogs = await FoodLog.find({ 
            userId: req.params.userId,
            date: { $gte: startOfDay, $lte: endOfDay }
        });
        res.json(foodLogs);
    } catch (error) {
        res.status(500).json({ message: 'Error fetching nutrition logs', error });
    }
});