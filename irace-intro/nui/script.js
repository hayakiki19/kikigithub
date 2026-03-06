/**
 * Project iRace - NUI Script
 * Street Racing Cinematic Intro Overlay
 */

const overlay = document.getElementById('overlay');
const serverNameEl = document.getElementById('serverName');
const locationName = document.getElementById('locationName');
const locationCounter = document.getElementById('locationCounter');
const subtitleContainer = document.getElementById('subtitleContainer');
const subtitleText = document.getElementById('subtitleText');
const progressFill = document.getElementById('progressFill');
const progressDots = document.getElementById('progressDots');
const voiceoverPlayer = document.getElementById('voiceoverPlayer');
const skipBtn = document.getElementById('skipBtn');
const nextBtn = document.getElementById('nextBtn');

let progressInterval = null;
let totalLocations = 0;
let currentLocation = 0;

// Listen for messages from the Lua client
window.addEventListener('message', function(event) {
    const data = event.data;

    switch (data.action) {
        case 'showOverlay':
            showOverlay(data);
            break;
        case 'hideOverlay':
            hideOverlay();
            break;
        case 'showSubtitle':
            showSubtitle(data);
            break;
        case 'playVoiceover':
            playVoiceover(data);
            break;
    }
});

function showOverlay(data) {
    overlay.classList.remove('hidden');
    serverNameEl.textContent = data.serverName || 'PROJECT iRACE';
    totalLocations = data.totalLocations || 0;
    currentLocation = 0;
    
    // Create progress dots
    createProgressDots(totalLocations);
    
    locationCounter.textContent = `1 / ${totalLocations}`;
    locationName.textContent = '-';
}

function createProgressDots(count) {
    progressDots.innerHTML = '';
    for (let i = 0; i < count; i++) {
        const dot = document.createElement('span');
        dot.className = 'dot';
        if (i === 0) dot.classList.add('active');
        progressDots.appendChild(dot);
    }
}

function updateProgressDots(currentIndex) {
    const dots = progressDots.querySelectorAll('.dot');
    dots.forEach((dot, index) => {
        dot.classList.remove('active', 'completed');
        if (index < currentIndex - 1) {
            dot.classList.add('completed');
        } else if (index === currentIndex - 1) {
            dot.classList.add('active');
        }
    });
}

function hideOverlay() {
    overlay.style.animation = 'fadeOut 0.5s ease-out';
    setTimeout(() => {
        overlay.classList.add('hidden');
        overlay.style.animation = '';
        subtitleContainer.classList.remove('visible');
        subtitleText.textContent = '';
        stopVoiceover();
    }, 500);
}

function showSubtitle(data) {
    currentLocation = data.locationIndex;
    
    // Update location info
    locationCounter.textContent = `${data.locationIndex} / ${data.totalLocations}`;
    locationName.textContent = data.locationName || '-';
    
    // Update progress dots
    updateProgressDots(data.locationIndex);

    // Stop any currently playing voiceover
    stopVoiceover();
    
    // Hide current subtitle
    subtitleContainer.classList.remove('visible');

    // Clear progress
    if (progressInterval) {
        clearInterval(progressInterval);
    }
    progressFill.style.width = '0%';

    // Show new subtitle after brief delay
    setTimeout(() => {
        subtitleText.textContent = data.subtitle || '';
        if (data.subtitle) {
            subtitleContainer.classList.add('visible');
        }

        // Animate progress bar
        const duration = data.duration || 8000;
        const startTime = Date.now();
        
        progressInterval = setInterval(() => {
            const elapsed = Date.now() - startTime;
            const progress = Math.min((elapsed / duration) * 100, 100);
            progressFill.style.width = progress + '%';
            
            if (progress >= 100) {
                clearInterval(progressInterval);
            }
        }, 50);
    }, 300);
}

function playVoiceover(data) {
    if (!data.file) return;
    
    // Stop any currently playing audio first
    voiceoverPlayer.pause();
    voiceoverPlayer.currentTime = 0;
    voiceoverPlayer.src = '';
    
    // Get just the filename
    let filename = data.file;
    if (filename.includes('/')) {
        filename = filename.split('/').pop();
    }
    
    // Try multiple path formats for FiveM NUI compatibility
    const pathsToTry = [
        'audio/' + filename,
        '../audio/' + filename,
        './audio/' + filename,
    ];
    
    let currentPathIndex = 0;
    
    function tryNextPath() {
        if (currentPathIndex >= pathsToTry.length) {
            return;
        }
        
        const audioPath = pathsToTry[currentPathIndex];
        
        const testAudio = new Audio();
        testAudio.volume = 0.8;
        
        testAudio.oncanplaythrough = function() {
            voiceoverPlayer.src = audioPath;
            voiceoverPlayer.volume = 0.8;
            voiceoverPlayer.play().catch(function(e) {});
        };
        
        testAudio.onerror = function() {
            currentPathIndex++;
            tryNextPath();
        };
        
        testAudio.src = audioPath;
        testAudio.load();
    }
    
    tryNextPath();
}

function stopVoiceover() {
    voiceoverPlayer.pause();
    voiceoverPlayer.currentTime = 0;
}

// Button click handlers
skipBtn?.addEventListener('click', function() {
    fetch(`https://${GetParentResourceName()}/skipIntro`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({}),
    });
});

nextBtn?.addEventListener('click', function() {
    fetch(`https://${GetParentResourceName()}/nextScene`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({}),
    });
});

// Keyboard shortcuts
document.addEventListener('keydown', function(e) {
    if (e.key === 'Enter') {
        fetch(`https://${GetParentResourceName()}/nextScene`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({}),
        });
    }
});
