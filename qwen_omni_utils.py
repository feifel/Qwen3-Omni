"""
Utility functions for Qwen3-Omni multimodal processing.
"""

def process_mm_info(messages, use_audio_in_video=False):
    """
    Extract multimedia information (audio, images, videos) from chat messages.
    
    Args:
        messages: List of message dictionaries with 'role' and 'content' keys
        use_audio_in_video: Whether to extract audio from video files
        
    Returns:
        tuple: (audios, images, videos) - Lists of multimedia data or None if empty
    """
    audios = []
    images = []
    videos = []
    
    for message in messages:
        if isinstance(message, dict):
            content = message.get('content', [])
            
            # Handle both string content and list content
            if isinstance(content, str):
                continue
                
            if isinstance(content, list):
                for item in content:
                    if isinstance(item, dict):
                        item_type = item.get('type', '')
                        
                        if item_type == 'audio':
                            audio_data = item.get('audio')
                            if audio_data:
                                audios.append(audio_data)
                                
                        elif item_type == 'image':
                            image_data = item.get('image')
                            if image_data:
                                images.append(image_data)
                                
                        elif item_type == 'video':
                            video_data = item.get('video')
                            if video_data:
                                videos.append(video_data)
    
    # Return None instead of empty lists
    return (
        audios if audios else None,
        images if images else None,
        videos if videos else None
    )
