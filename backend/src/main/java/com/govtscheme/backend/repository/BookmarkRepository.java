package com.govtscheme.backend.repository;

import com.govtscheme.backend.entity.Bookmark;
import org.springframework.data.jpa.repository.JpaRepository;

// Performs database operations on bookmarks
public interface BookmarkRepository
        extends JpaRepository<Bookmark, Integer> {

}