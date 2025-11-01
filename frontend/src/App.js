const { useState, useEffect } = React;

const API_BASE_URL = 'http://localhost:8080/api';

// API Service
const api = {
    getAllPolls: () => axios.get(`${API_BASE_URL}/polls`),
    getActivePolls: () => axios.get(`${API_BASE_URL}/polls/active`),
    getPollById: (id) => axios.get(`${API_BASE_URL}/polls/${id}`),
    createPoll: (data) => axios.post(`${API_BASE_URL}/polls`, data),
    closePoll: (id) => axios.put(`${API_BASE_URL}/polls/${id}/close`),
    castVote: (data) => axios.post(`${API_BASE_URL}/votes`, data),
    checkIfVoted: (pollId, email) => axios.get(`${API_BASE_URL}/votes/check`, {
        params: { pollId, voterEmail: email }
    })
};

// Create Poll Component
function CreatePoll({ onPollCreated }) {
    const [title, setTitle] = useState('');
    const [description, setDescription] = useState('');
    const [endDate, setEndDate] = useState('');
    const [options, setOptions] = useState(['', '']);
    const [message, setMessage] = useState('');

    const addOption = () => {
        setOptions([...options, '']);
    };

    const removeOption = (index) => {
        if (options.length > 2) {
            setOptions(options.filter((_, i) => i !== index));
        }
    };

    const updateOption = (index, value) => {
        const newOptions = [...options];
        newOptions[index] = value;
        setOptions(newOptions);
    };

    const handleSubmit = async (e) => {
        e.preventDefault();
        
        const validOptions = options.filter(opt => opt.trim() !== '');
        if (validOptions.length < 2) {
            setMessage('Please provide at least 2 options');
            return;
        }

        try {
            const pollData = {
                title,
                description,
                endDate: endDate ? new Date(endDate).toISOString() : null,
                options: validOptions
            };

            await api.createPoll(pollData);
            setMessage('Poll created successfully!');
            setTitle('');
            setDescription('');
            setEndDate('');
            setOptions(['', '']);
            
            if (onPollCreated) onPollCreated();
        } catch (error) {
            setMessage('Error creating poll: ' + (error.response?.data?.message || error.message));
        }
    };

    return (
        <div className="container">
            <h2>Create New Poll</h2>
            {message && (
                <div className={`alert ${message.includes('Error') ? 'alert-error' : 'alert-success'}`}>
                    {message}
                </div>
            )}
            <form onSubmit={handleSubmit}>
                <div className="form-group">
                    <label>Poll Title *</label>
                    <input
                        type="text"
                        value={title}
                        onChange={(e) => setTitle(e.target.value)}
                        required
                        placeholder="Enter poll title"
                    />
                </div>

                <div className="form-group">
                    <label>Description</label>
                    <textarea
                        value={description}
                        onChange={(e) => setDescription(e.target.value)}
                        placeholder="Enter poll description (optional)"
                    />
                </div>

                <div className="form-group">
                    <label>End Date (Optional)</label>
                    <input
                        type="datetime-local"
                        value={endDate}
                        onChange={(e) => setEndDate(e.target.value)}
                    />
                </div>

                <div className="form-group">
                    <label>Options *</label>
                    <div className="options-list">
                        {options.map((option, index) => (
                            <div key={index} className="option-item">
                                <input
                                    type="text"
                                    value={option}
                                    onChange={(e) => updateOption(index, e.target.value)}
                                    placeholder={`Option ${index + 1}`}
                                    required
                                />
                                {options.length > 2 && (
                                    <button
                                        type="button"
                                        className="btn btn-danger"
                                        onClick={() => removeOption(index)}
                                    >
                                        Remove
                                    </button>
                                )}
                            </div>
                        ))}
                    </div>
                    <button type="button" className="btn btn-secondary" onClick={addOption}>
                        Add Option
                    </button>
                </div>

                <button type="submit" className="btn btn-primary">
                    Create Poll
                </button>
            </form>
        </div>
    );
}

// Poll List Component
function PollList({ onSelectPoll }) {
    const [polls, setPolls] = useState([]);
    const [loading, setLoading] = useState(true);
    const [filter, setFilter] = useState('all');

    useEffect(() => {
        loadPolls();
    }, [filter]);

    const loadPolls = async () => {
        try {
            setLoading(true);
            const response = filter === 'active' 
                ? await api.getActivePolls() 
                : await api.getAllPolls();
            setPolls(response.data);
        } catch (error) {
            console.error('Error loading polls:', error);
        } finally {
            setLoading(false);
        }
    };

    if (loading) {
        return <div className="loading">Loading polls...</div>;
    }

    return (
        <div className="container">
            <h2>Available Polls</h2>
            
            <div style={{ marginBottom: '20px' }}>
                <button 
                    className={`btn ${filter === 'all' ? 'btn-primary' : 'btn-secondary'}`}
                    onClick={() => setFilter('all')}
                >
                    All Polls
                </button>
                <button 
                    className={`btn ${filter === 'active' ? 'btn-primary' : 'btn-secondary'}`}
                    onClick={() => setFilter('active')}
                >
                    Active Polls
                </button>
            </div>

            {polls.length === 0 ? (
                <p>No polls available</p>
            ) : (
                <div className="polls-grid">
                    {polls.map(poll => (
                        <div 
                            key={poll.id} 
                            className="poll-card"
                            onClick={() => onSelectPoll(poll.id)}
                        >
                            <h3>{poll.title}</h3>
                            <p>{poll.description}</p>
                            <div>
                                <span className={`poll-status ${poll.status.toLowerCase()}`}>
                                    {poll.status}
                                </span>
                                <p style={{ marginTop: '10px', fontSize: '0.9rem', color: '#666' }}>
                                    Total Votes: {poll.totalVotes || 0}
                                </p>
                            </div>
                        </div>
                    ))}
                </div>
            )}
        </div>
    );
}

// Poll Detail Component
function PollDetail({ pollId, onBack }) {
    const [poll, setPoll] = useState(null);
    const [loading, setLoading] = useState(true);
    const [selectedOption, setSelectedOption] = useState(null);
    const [voterEmail, setVoterEmail] = useState('');
    const [voterName, setVoterName] = useState('');
    const [hasVoted, setHasVoted] = useState(false);
    const [message, setMessage] = useState('');
    const [showVoterForm, setShowVoterForm] = useState(false);

    useEffect(() => {
        loadPoll();
    }, [pollId]);

    const loadPoll = async () => {
        try {
            setLoading(true);
            const response = await api.getPollById(pollId);
            setPoll(response.data);
        } catch (error) {
            setMessage('Error loading poll: ' + error.message);
        } finally {
            setLoading(false);
        }
    };

    const checkVotingStatus = async () => {
        if (!voterEmail) return;
        
        try {
            const response = await api.checkIfVoted(pollId, voterEmail);
            setHasVoted(response.data.hasVoted);
            if (response.data.hasVoted) {
                setMessage('You have already voted in this poll');
            }
        } catch (error) {
            console.error('Error checking vote status:', error);
        }
    };

    const handleVote = async () => {
        if (!selectedOption) {
            setMessage('Please select an option');
            return;
        }

        if (!voterEmail || !voterName) {
            setShowVoterForm(true);
            return;
        }

        try {
            await api.castVote({
                pollId: poll.id,
                optionId: selectedOption,
                voterEmail,
                voterName
            });
            setMessage('Vote cast successfully!');
            setHasVoted(true);
            loadPoll();
        } catch (error) {
            setMessage('Error casting vote: ' + (error.response?.data?.message || error.message));
        }
    };

    const handleVoterSubmit = (e) => {
        e.preventDefault();
        checkVotingStatus();
        setShowVoterForm(false);
    };

    if (loading) {
        return <div className="loading">Loading poll...</div>;
    }

    if (!poll) {
        return <div className="container">Poll not found</div>;
    }

    const isActive = poll.status === 'ACTIVE';

    return (
        <div className="container">
            <div className="back-button">
                <button className="btn btn-secondary" onClick={onBack}>
                    ← Back to Polls
                </button>
            </div>

            <div className="poll-detail">
                <h2>{poll.title}</h2>
                <p>{poll.description}</p>
                <span className={`poll-status ${poll.status.toLowerCase()}`}>
                    {poll.status}
                </span>

                {message && (
                    <div className={`alert ${message.includes('Error') ? 'alert-error' : 'alert-success'}`}>
                        {message}
                    </div>
                )}

                {showVoterForm && (
                    <div className="voter-form">
                        <h3>Enter Your Details</h3>
                        <form onSubmit={handleVoterSubmit}>
                            <div className="form-group">
                                <label>Email *</label>
                                <input
                                    type="email"
                                    value={voterEmail}
                                    onChange={(e) => setVoterEmail(e.target.value)}
                                    required
                                />
                            </div>
                            <div className="form-group">
                                <label>Name *</label>
                                <input
                                    type="text"
                                    value={voterName}
                                    onChange={(e) => setVoterName(e.target.value)}
                                    required
                                />
                            </div>
                            <button type="submit" className="btn btn-primary">
                                Continue
                            </button>
                        </form>
                    </div>
                )}

                {isActive && !hasVoted && !showVoterForm && (
                    <div className="voting-options">
                        <h3>Cast Your Vote</h3>
                        {poll.options.map(option => (
                            <div 
                                key={option.id}
                                className={`voting-option ${selectedOption === option.id ? 'selected' : ''}`}
                                onClick={() => setSelectedOption(option.id)}
                            >
                                <input
                                    type="radio"
                                    name="vote"
                                    checked={selectedOption === option.id}
                                    onChange={() => setSelectedOption(option.id)}
                                />
                                <label>{option.optionText}</label>
                            </div>
                        ))}
                        <button 
                            className="btn btn-success" 
                            onClick={handleVote}
                            style={{ marginTop: '20px' }}
                        >
                            Submit Vote
                        </button>
                    </div>
                )}

                <div className="results-container">
                    <h3>Results</h3>
                    <p>Total Votes: {poll.totalVotes}</p>
                    {poll.options.map(option => (
                        <div key={option.id} className="result-item">
                            <div className="result-label">
                                <span>{option.optionText}</span>
                                <span>{option.voteCount} votes</span>
                            </div>
                            <div className="result-bar">
                                <div 
                                    className="result-fill" 
                                    style={{ width: `${option.percentage || 0}%` }}
                                >
                                    {option.percentage > 0 && `${option.percentage}%`}
                                </div>
                            </div>
                        </div>
                    ))}
                </div>
            </div>
        </div>
    );
}

// Main App Component
function App() {
    const [activeTab, setActiveTab] = useState('polls');
    const [selectedPollId, setSelectedPollId] = useState(null);

    const handleSelectPoll = (pollId) => {
        setSelectedPollId(pollId);
        setActiveTab('detail');
    };

    const handleBackToPolls = () => {
        setSelectedPollId(null);
        setActiveTab('polls');
    };

    const handlePollCreated = () => {
        setActiveTab('polls');
    };

    return (
        <div>
            <div className="header">
                <h1>🗳️ Online Voting System</h1>
                <p>Create polls, cast votes, and view results in real-time</p>
            </div>

            {activeTab !== 'detail' && (
                <div className="container">
                    <div className="nav-tabs">
                        <button 
                            className={`nav-tab ${activeTab === 'polls' ? 'active' : ''}`}
                            onClick={() => setActiveTab('polls')}
                        >
                            View Polls
                        </button>
                        <button 
                            className={`nav-tab ${activeTab === 'create' ? 'active' : ''}`}
                            onClick={() => setActiveTab('create')}
                        >
                            Create Poll
                        </button>
                    </div>
                </div>
            )}

            {activeTab === 'polls' && <PollList onSelectPoll={handleSelectPoll} />}
            {activeTab === 'create' && <CreatePoll onPollCreated={handlePollCreated} />}
            {activeTab === 'detail' && selectedPollId && (
                <PollDetail pollId={selectedPollId} onBack={handleBackToPolls} />
            )}
        </div>
    );
}

// Render the app
const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(<App />);
