package edu.kirkwood.dao;

import java.util.List;

public interface DestinationDAO<T> {

    /**
     * Retrieves all destinations from the data source that match the country name
     * @param country The name of the country to search for
     * @return A list of all destinations that match the country name
     */
    List<T> search(String country);
}

