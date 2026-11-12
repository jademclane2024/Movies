
package edu.kirkwood.view;

import static edu.kirkwood.view.UIUtility.displayMessage;

public class Messages {

    /**
     * Displays the application's welcome message.
     */
    public static void hello() {
        displayMessage("Welcome to the Movie and Travel Destination Search Application");
    }

    /**
     * Displays the application's farewell message.
     */
    public static void goodbye() {
        displayMessage("Thank you for using the Movie and Travel Destination Search Application. Goodbye!");
    }

    /**
     * Displays a message when no movies match the search.
     *
     * @param title The movie title searched for
     */
    public static void noMoviesFound(String title) {
        displayMessage("No movies matching '" + title + "' were found.");
    }

    /**
     * Displays a message when no destinations match the search.
     *
     * @param country The country name searched for
     */
    public static void noDestinationsFound(String country) {
        displayMessage("No destinations matching '" + country + "' were found.");
    }
}
